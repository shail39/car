package handlers

import (
	"encoding/json"
	"fmt"
	"net/http"
	"net/url"
	"os"
	"strings"
	"time"

	"carmanager/internal/db"

	"github.com/gorilla/mux"
)

// VinHistory is an aggregated, CarFax-style report for one VIN. NHTSA sections
// (decode, recalls, complaints) are always populated from free government data.
// Auction/title/ownership sections come from paid providers and stay empty
// until the matching API key is configured.
type VinHistory struct {
	VIN        string            `json:"vin"`
	FetchedAt  string            `json:"fetched_at"`
	Decode     VinDecode         `json:"decode"`
	Recalls    []VinRecall       `json:"recalls"`
	Complaints []VinComplaint    `json:"complaints"`
	// NHTSA recalls and complaints are reported at the make/model/year level,
	// not per individual VIN. These totals reflect the full model counts; the
	// lists above are capped for payload size.
	RecallsTotal    int         `json:"recalls_total"`
	ComplaintsTotal int         `json:"complaints_total"`
	ModelLevelNote  string      `json:"model_level_note"`
	Auction         *VinAuction `json:"auction"` // nil unless a provider is configured
	Sources         []string    `json:"sources"` // data sources that responded
	Providers  map[string]string `json:"providers"` // provider -> status (ok|not_configured|error)
	Errors     []string          `json:"errors,omitempty"`
}

const maxComplaintsReturned = 50

type VinDecode struct {
	ModelYear     string `json:"model_year"`
	Make          string `json:"make"`
	Model         string `json:"model"`
	Trim          string `json:"trim"`
	BodyClass     string `json:"body_class"`
	VehicleType   string `json:"vehicle_type"`
	Engine        string `json:"engine"`
	Cylinders     string `json:"cylinders"`
	DisplacementL string `json:"displacement_l"`
	FuelType      string `json:"fuel_type"`
	DriveType     string `json:"drive_type"`
	Transmission  string `json:"transmission"`
	Doors         string `json:"doors"`
	Manufacturer  string `json:"manufacturer"`
	PlantCity     string `json:"plant_city"`
	PlantCountry  string `json:"plant_country"`
	ErrorText     string `json:"error_text"`
}

type VinRecall struct {
	Campaign    string `json:"campaign"`
	Component   string `json:"component"`
	Summary     string `json:"summary"`
	Consequence string `json:"consequence"`
	Remedy      string `json:"remedy"`
	ReportDate  string `json:"report_date"`
}

type VinComplaint struct {
	ODINumber  int64  `json:"odi_number"`
	Components string `json:"components"`
	Summary    string `json:"summary"`
	Crash      bool   `json:"crash"`
	Fire       bool   `json:"fire"`
	Injuries   int    `json:"injuries"`
	Deaths     int    `json:"deaths"`
	FiledDate  string `json:"filed_date"`
}

// VinAuction holds salvage/auction history (Copart/IAAI) from a paid provider.
type VinAuction struct {
	Provider string             `json:"provider"`
	Records  []VinAuctionRecord `json:"records"`
}

type VinAuctionRecord struct {
	Date         string   `json:"date"`
	Source       string   `json:"source"` // Copart / IAAI
	LotNumber    string   `json:"lot_number"`
	Damage       string   `json:"damage"`
	Odometer     string   `json:"odometer"`
	TitleType    string   `json:"title_type"`
	SalePrice    string   `json:"sale_price"`
	PhotoURLs    []string `json:"photo_urls"`
}

const vinCacheMaxAge = 7 * 24 * time.Hour

func httpGetJSON(rawurl string, out interface{}) error {
	client := &http.Client{Timeout: 15 * time.Second}
	req, _ := http.NewRequest("GET", rawurl, nil)
	req.Header.Set("Accept", "application/json")
	req.Header.Set("User-Agent", "WrenchLogs/1.0")
	resp, err := client.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.StatusCode != 200 {
		return fmt.Errorf("status %d", resp.StatusCode)
	}
	return json.NewDecoder(resp.Body).Decode(out)
}

// GetVinHistory returns an aggregated history report for the VIN in the path.
// Results are cached for a week; ?refresh=1 forces a fresh fetch.
func GetVinHistory(w http.ResponseWriter, r *http.Request) {
	vin := strings.ToUpper(strings.TrimSpace(mux.Vars(r)["vin"]))
	if len(vin) < 11 || len(vin) > 17 {
		http.Error(w, `{"error":"invalid VIN"}`, 400)
		return
	}

	if r.URL.Query().Get("refresh") != "1" {
		if cached, ok := cachedVinHistory(vin); ok {
			w.Write(cached)
			return
		}
	}

	h := VinHistory{
		VIN:       vin,
		FetchedAt: time.Now().UTC().Format(time.RFC3339),
		Recalls:   []VinRecall{},
		Complaints: []VinComplaint{},
		Sources:   []string{},
		Providers: map[string]string{},
	}

	h.Decode = fetchNHTSADecode(vin, &h)
	if h.Decode.Make != "" {
		h.Sources = append(h.Sources, "NHTSA")
		fetchNHTSARecalls(h.Decode, &h)
		fetchNHTSAComplaints(h.Decode, &h)
		if h.RecallsTotal > 0 || h.ComplaintsTotal > 0 {
			h.ModelLevelNote = "Recalls and complaints are reported by NHTSA for this year/make/model, not for this specific VIN."
		}
	}
	fetchAuctionProvider(vin, &h)

	body, _ := json.Marshal(h)
	storeVinHistory(vin, body)
	w.Write(body)
}

func fetchNHTSADecode(vin string, h *VinHistory) VinDecode {
	var resp struct {
		Results []map[string]string `json:"Results"`
	}
	u := fmt.Sprintf("https://vpic.nhtsa.dot.gov/api/vehicles/DecodeVinValues/%s?format=json", url.PathEscape(vin))
	if err := httpGetJSON(u, &resp); err != nil {
		h.Errors = append(h.Errors, "decode: "+err.Error())
		return VinDecode{}
	}
	if len(resp.Results) == 0 {
		return VinDecode{}
	}
	m := resp.Results[0]
	return VinDecode{
		ModelYear:     m["ModelYear"],
		Make:          strings.Title(strings.ToLower(m["Make"])),
		Model:         m["Model"],
		Trim:          m["Trim"],
		BodyClass:     m["BodyClass"],
		VehicleType:   m["VehicleType"],
		Engine:        strings.TrimSpace(m["EngineModel"] + " " + m["EngineConfiguration"]),
		Cylinders:     m["EngineCylinders"],
		DisplacementL: m["DisplacementL"],
		FuelType:      m["FuelTypePrimary"],
		DriveType:     m["DriveType"],
		Transmission:  strings.TrimSpace(m["TransmissionStyle"] + " " + m["TransmissionSpeeds"]),
		Doors:         m["Doors"],
		Manufacturer:  m["Manufacturer"],
		PlantCity:     m["PlantCity"],
		PlantCountry:  m["PlantCountry"],
		ErrorText:     m["ErrorText"],
	}
}

func fetchNHTSARecalls(d VinDecode, h *VinHistory) {
	if d.Make == "" || d.Model == "" || d.ModelYear == "" {
		return
	}
	var resp struct {
		Results []struct {
			NHTSACampaignNumber string `json:"NHTSACampaignNumber"`
			Component           string `json:"Component"`
			Summary             string `json:"Summary"`
			Consequence         string `json:"Consequence"`
			Remedy              string `json:"Remedy"`
			ReportReceivedDate  string `json:"ReportReceivedDate"`
		} `json:"results"`
	}
	u := fmt.Sprintf("https://api.nhtsa.gov/recalls/recallsByVehicle?make=%s&model=%s&modelYear=%s",
		url.QueryEscape(d.Make), url.QueryEscape(d.Model), url.QueryEscape(d.ModelYear))
	if err := httpGetJSON(u, &resp); err != nil {
		h.Errors = append(h.Errors, "recalls: "+err.Error())
		return
	}
	h.RecallsTotal = len(resp.Results)
	for _, rc := range resp.Results {
		h.Recalls = append(h.Recalls, VinRecall{
			Campaign: rc.NHTSACampaignNumber, Component: rc.Component, Summary: rc.Summary,
			Consequence: rc.Consequence, Remedy: rc.Remedy, ReportDate: rc.ReportReceivedDate,
		})
	}
}

func fetchNHTSAComplaints(d VinDecode, h *VinHistory) {
	if d.Make == "" || d.Model == "" || d.ModelYear == "" {
		return
	}
	var resp struct {
		Count   int `json:"count"`
		Results []struct {
			ODINumber  int64  `json:"odiNumber"`
			Crash      bool   `json:"crash"`
			Fire       bool   `json:"fire"`
			Injuries   int    `json:"numberOfInjuries"`
			Deaths     int    `json:"numberOfDeaths"`
			DateFiled  string `json:"dateComplaintFiled"`
			Components string `json:"components"`
			Summary    string `json:"summary"`
		} `json:"results"`
	}
	u := fmt.Sprintf("https://api.nhtsa.gov/complaints/complaintsByVehicle?make=%s&model=%s&modelYear=%s",
		url.QueryEscape(d.Make), url.QueryEscape(d.Model), url.QueryEscape(d.ModelYear))
	if err := httpGetJSON(u, &resp); err != nil {
		h.Errors = append(h.Errors, "complaints: "+err.Error())
		return
	}
	h.ComplaintsTotal = resp.Count
	for i, c := range resp.Results {
		if i >= maxComplaintsReturned {
			break
		}
		h.Complaints = append(h.Complaints, VinComplaint{
			ODINumber: c.ODINumber, Components: c.Components, Summary: c.Summary,
			Crash: c.Crash, Fire: c.Fire, Injuries: c.Injuries, Deaths: c.Deaths, FiledDate: c.DateFiled,
		})
	}
}

// fetchAuctionProvider fills the auction section from a paid provider when one
// is configured via env var. Until then it records the provider as unconfigured
// so the frontend can show an informative placeholder.
func fetchAuctionProvider(vin string, h *VinHistory) {
	if os.Getenv("APIBARA_API_KEY") == "" {
		h.Providers["apibara"] = "not_configured"
		return
	}
	// Endpoint/response shape to be wired once the Apibara account + docs are
	// available; keep the key check so enabling it is a one-place change.
	h.Providers["apibara"] = "not_configured"
}

func cachedVinHistory(vin string) ([]byte, bool) {
	var data []byte
	var fetchedAt time.Time
	err := db.DB.QueryRow(`SELECT data, fetched_at FROM vin_history_cache WHERE vin=$1`, vin).Scan(&data, &fetchedAt)
	if err != nil {
		return nil, false
	}
	if time.Since(fetchedAt) > vinCacheMaxAge {
		return nil, false
	}
	return data, true
}

func storeVinHistory(vin string, data []byte) {
	db.DB.Exec(`
		INSERT INTO vin_history_cache(vin, data, fetched_at) VALUES($1,$2,NOW())
		ON CONFLICT (vin) DO UPDATE SET data=$2, fetched_at=NOW()`, vin, data)
}
