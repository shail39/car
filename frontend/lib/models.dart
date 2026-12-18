class Car {
  final int? id;
  final String make;
  final String model;
  final int year;
  final String vin;
  final String auctionName;
  final String purchaseDate;
  final double purchasePrice;
  final double auctionFees;
  final double transportCost;
  final String paidByPurchase;
  final String paidByTransport;
  final String status;
  final double? salePrice;
  final String notes;
  final double totalExpenses;
  final double overheadShare;
  final double totalCost;
  final double? profit;
  final double? marketPrice;
  final List<CarPartner> partners;
  final List<Expense> expenses;
  final List<CarPayment> payments;

  Car({
    this.id,
    required this.make,
    required this.model,
    required this.year,
    this.vin = '',
    this.auctionName = '',
    this.purchaseDate = '',
    required this.purchasePrice,
    this.auctionFees = 0,
    this.transportCost = 0,
    this.paidByPurchase = '',
    this.paidByTransport = '',
    this.status = 'purchased',
    this.salePrice,
    this.notes = '',
    this.totalExpenses = 0,
    this.overheadShare = 0,
    this.totalCost = 0,
    this.profit,
    this.marketPrice,
    this.partners = const [],
    this.expenses = const [],
    this.payments = const [],
  });

  factory Car.fromJson(Map<String, dynamic> j) => Car(
        id: j['id'],
        make: j['make'] ?? '',
        model: j['model'] ?? '',
        year: j['year'] ?? 0,
        vin: j['vin'] ?? '',
        auctionName: j['auction_name'] ?? '',
        purchaseDate: j['purchase_date'] ?? '',
        purchasePrice: (j['purchase_price'] ?? 0).toDouble(),
        auctionFees: (j['auction_fees'] ?? 0).toDouble(),
        transportCost: (j['transport_cost'] ?? 0).toDouble(),
        paidByPurchase: j['paid_by_purchase'] ?? '',
        paidByTransport: j['paid_by_transport'] ?? '',
        status: j['status'] ?? 'purchased',
        salePrice: j['sale_price']?.toDouble(),
        notes: j['notes'] ?? '',
        totalExpenses: (j['total_expenses'] ?? 0).toDouble(),
        overheadShare: (j['overhead_share'] ?? 0).toDouble(),
        totalCost: (j['total_cost'] ?? 0).toDouble(),
        profit: j['profit']?.toDouble(),
        marketPrice: j['market_price']?.toDouble(),
        partners: (j['partners'] as List? ?? []).map((e) => CarPartner.fromJson(e)).toList(),
        expenses: (j['expenses'] as List? ?? []).map((e) => Expense.fromJson(e)).toList(),
        payments: (j['payments'] as List? ?? []).map((e) => CarPayment.fromJson(e)).toList(),
      );

  Map<String, dynamic> toJson() => {
        'make': make,
        'model': model,
        'year': year,
        'vin': vin,
        'auction_name': auctionName,
        'purchase_date': purchaseDate,
        'purchase_price': purchasePrice,
        'auction_fees': auctionFees,
        'transport_cost': transportCost,
        'paid_by_purchase': paidByPurchase,
        'paid_by_transport': paidByTransport,
        'status': status,
        'sale_price': salePrice,
        'notes': notes,
        'market_price': marketPrice,
      };

  String get displayName => '$year $make $model';
}

/// An account-level overhead expense (rent, consumables, etc.), not tied to a car.
class OtherExpense {
  final int? id;
  final String category;
  final String description;
  final double amount;
  final String paidBy;
  final String expenseDate;

  OtherExpense({
    this.id,
    required this.category,
    this.description = '',
    required this.amount,
    this.paidBy = '',
    this.expenseDate = '',
  });

  factory OtherExpense.fromJson(Map<String, dynamic> j) => OtherExpense(
        id: j['id'],
        category: j['category'] ?? '',
        description: j['description'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        paidBy: j['paid_by'] ?? '',
        expenseDate: j['expense_date'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'category': category,
        'description': description,
        'amount': amount,
        'paid_by': paidBy,
        'expense_date': expenseDate,
      };
}

class Partner {
  final int? id;
  final String name;
  final String phone;
  final String email;

  Partner({this.id, required this.name, this.phone = '', this.email = ''});

  factory Partner.fromJson(Map<String, dynamic> j) => Partner(
        id: j['id'],
        name: j['name'] ?? '',
        phone: j['phone'] ?? '',
        email: j['email'] ?? '',
      );

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone, 'email': email};
}

class CarPartner {
  final int? id;
  final int carId;
  final int partnerId;
  final double sharePct;
  final Partner? partner;

  CarPartner({this.id, required this.carId, required this.partnerId, this.sharePct = 50, this.partner});

  factory CarPartner.fromJson(Map<String, dynamic> j) => CarPartner(
        id: j['id'],
        carId: j['car_id'] ?? 0,
        partnerId: j['partner_id'] ?? 0,
        sharePct: (j['share_pct'] ?? 50).toDouble(),
        partner: j['partner'] != null ? Partner.fromJson(j['partner']) : null,
      );

  Map<String, dynamic> toJson() => {'partner_id': partnerId, 'share_pct': sharePct};
}

class Expense {
  final int? id;
  final int carId;
  final String category;
  final String description;
  final double amount;
  final String paidBy;
  final String expenseDate;
  final String partNumber;
  final double quantity;
  final double unitPrice;
  final int? receiptId;

  Expense({
    this.id,
    required this.carId,
    required this.category,
    this.description = '',
    required this.amount,
    this.paidBy = '',
    this.expenseDate = '',
    this.partNumber = '',
    this.quantity = 1,
    this.unitPrice = 0,
    this.receiptId,
  });

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: j['id'],
        carId: j['car_id'] ?? 0,
        category: j['category'] ?? '',
        description: j['description'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        paidBy: j['paid_by'] ?? '',
        expenseDate: j['expense_date'] ?? '',
        partNumber: j['part_number'] ?? '',
        quantity: (j['quantity'] ?? 1).toDouble(),
        unitPrice: (j['unit_price'] ?? 0).toDouble(),
        receiptId: j['receipt_id'],
      );

  Map<String, dynamic> toJson() => {
        'category': category,
        'description': description,
        'amount': amount,
        'paid_by': paidBy,
        'expense_date': expenseDate,
        'part_number': partNumber,
        'quantity': quantity,
        'unit_price': unitPrice,
        'receipt_id': receiptId,
      };

  Expense copyWith({
    int? carId,
    String? category,
    String? description,
    double? amount,
    String? paidBy,
    String? expenseDate,
    String? partNumber,
    double? quantity,
    double? unitPrice,
    int? receiptId,
  }) =>
      Expense(
        id: id,
        carId: carId ?? this.carId,
        category: category ?? this.category,
        description: description ?? this.description,
        amount: amount ?? this.amount,
        paidBy: paidBy ?? this.paidBy,
        expenseDate: expenseDate ?? this.expenseDate,
        partNumber: partNumber ?? this.partNumber,
        quantity: quantity ?? this.quantity,
        unitPrice: unitPrice ?? this.unitPrice,
        receiptId: receiptId ?? this.receiptId,
      );
}

class ReceiptScanResult {
  final int receiptId;
  final String vendor;
  final String receiptDate;
  final List<Expense> items;

  ReceiptScanResult({
    required this.receiptId,
    required this.vendor,
    required this.receiptDate,
    required this.items,
  });

  factory ReceiptScanResult.fromJson(Map<String, dynamic> j, int carId) {
    final receiptId = j['receipt_id'] ?? 0;
    final receiptDate = j['receipt_date'] ?? '';
    return ReceiptScanResult(
      receiptId: receiptId,
      vendor: j['vendor'] ?? '',
      receiptDate: receiptDate,
      items: (j['items'] as List? ?? [])
          .map((e) => Expense.fromJson(e).copyWith(
                carId: carId,
                receiptId: receiptId,
                expenseDate: receiptDate,
              ))
          .toList(),
    );
  }
}

class CarPayment {
  final int? id;
  final int carId;
  final String paymentType; // 'purchase' | 'transport'
  final String paidBy;
  final double amount;
  final String notes;

  CarPayment({
    this.id,
    required this.carId,
    required this.paymentType,
    required this.paidBy,
    required this.amount,
    this.notes = '',
  });

  factory CarPayment.fromJson(Map<String, dynamic> j) => CarPayment(
        id: j['id'],
        carId: j['car_id'] ?? 0,
        paymentType: j['payment_type'] ?? 'purchase',
        paidBy: j['paid_by'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        notes: j['notes'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'payment_type': paymentType,
        'paid_by': paidBy,
        'amount': amount,
        'notes': notes,
      };

  CarPayment copyWith({String? paidBy, double? amount, String? notes}) => CarPayment(
        id: id,
        carId: carId,
        paymentType: paymentType,
        paidBy: paidBy ?? this.paidBy,
        amount: amount ?? this.amount,
        notes: notes ?? this.notes,
      );
}

class AnalysisResult {
  final double marketValueLow;
  final double marketValueHigh;
  final double recommendedPrice;
  final double profitPotentialLow;
  final double profitPotentialHigh;
  final String dealRating;
  final List<String> tips;
  final String summary;

  AnalysisResult({
    required this.marketValueLow,
    required this.marketValueHigh,
    required this.recommendedPrice,
    required this.profitPotentialLow,
    required this.profitPotentialHigh,
    required this.dealRating,
    required this.tips,
    required this.summary,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> j) => AnalysisResult(
        marketValueLow: (j['market_value_low'] ?? 0).toDouble(),
        marketValueHigh: (j['market_value_high'] ?? 0).toDouble(),
        recommendedPrice: (j['recommended_price'] ?? 0).toDouble(),
        profitPotentialLow: (j['profit_potential_low'] ?? 0).toDouble(),
        profitPotentialHigh: (j['profit_potential_high'] ?? 0).toDouble(),
        dealRating: j['deal_rating'] ?? '',
        tips: (j['tips'] as List? ?? []).map((e) => e.toString()).toList(),
        summary: j['summary'] ?? '',
      );
}

class DashboardStats {
  final int totalCars;
  final int activeCars;
  final int soldCars;
  final double totalInvested;
  final double totalRepairs;
  final double totalOverhead;
  final double totalProfit;
  final double pendingRepairs;

  DashboardStats({
    this.totalCars = 0,
    this.activeCars = 0,
    this.soldCars = 0,
    this.totalInvested = 0,
    this.totalRepairs = 0,
    this.totalOverhead = 0,
    this.totalProfit = 0,
    this.pendingRepairs = 0,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
        totalCars: j['total_cars'] ?? 0,
        activeCars: j['active_cars'] ?? 0,
        soldCars: j['sold_cars'] ?? 0,
        totalInvested: (j['total_invested'] ?? 0).toDouble(),
        totalRepairs: (j['total_repairs'] ?? 0).toDouble(),
        totalOverhead: (j['total_overhead'] ?? 0).toDouble(),
        totalProfit: (j['total_profit'] ?? 0).toDouble(),
        pendingRepairs: (j['pending_repairs'] ?? 0).toDouble(),
      );
}

class PartnerBalance {
  final String partner;
  final double totalPaid;
  final double totalOwed;
  final double net;

  PartnerBalance({required this.partner, required this.totalPaid, required this.totalOwed, required this.net});

  factory PartnerBalance.fromJson(Map<String, dynamic> j) => PartnerBalance(
        partner: j['partner'] ?? '',
        totalPaid: (j['total_paid'] ?? 0).toDouble(),
        totalOwed: (j['total_owed'] ?? 0).toDouble(),
        net: (j['net'] ?? 0).toDouble(),
      );
}

class Settlement {
  final String from;
  final String to;
  final double amount;

  Settlement({required this.from, required this.to, required this.amount});

  factory Settlement.fromJson(Map<String, dynamic> j) => Settlement(
        from: j['from'] ?? '',
        to: j['to'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
      );
}

class PartnerCarShare {
  final String partner;
  final double paid;
  final double owed;
  final double net;

  PartnerCarShare({required this.partner, required this.paid, required this.owed, required this.net});

  factory PartnerCarShare.fromJson(Map<String, dynamic> j) => PartnerCarShare(
        partner: j['partner'] ?? '',
        paid: (j['paid'] ?? 0).toDouble(),
        owed: (j['owed'] ?? 0).toDouble(),
        net: (j['net'] ?? 0).toDouble(),
      );
}

class CarInsight {
  final int carId;
  final String carName;
  final String status;
  final double totalCost;
  final double? salePrice;
  final double? profit;
  final List<PartnerCarShare> breakdown;
  final List<Settlement> settlements;

  CarInsight({
    required this.carId,
    required this.carName,
    required this.status,
    this.totalCost = 0,
    this.salePrice,
    this.profit,
    required this.breakdown,
    this.settlements = const [],
  });

  factory CarInsight.fromJson(Map<String, dynamic> j) => CarInsight(
        carId: j['car_id'] ?? 0,
        carName: j['car_name'] ?? '',
        status: j['status'] ?? '',
        totalCost: (j['total_cost'] ?? 0).toDouble(),
        salePrice: j['sale_price']?.toDouble(),
        profit: j['profit']?.toDouble(),
        breakdown: (j['breakdown'] as List? ?? []).map((e) => PartnerCarShare.fromJson(e)).toList(),
        settlements: (j['settlements'] as List? ?? []).map((e) => Settlement.fromJson(e)).toList(),
      );
}

class Insights {
  final List<PartnerBalance> partnerBalances;
  final List<Settlement> settlements;
  final List<CarInsight> carInsights;

  Insights({required this.partnerBalances, required this.settlements, required this.carInsights});

  factory Insights.fromJson(Map<String, dynamic> j) => Insights(
        partnerBalances: (j['partner_balances'] as List? ?? []).map((e) => PartnerBalance.fromJson(e)).toList(),
        settlements: (j['settlements'] as List? ?? []).map((e) => Settlement.fromJson(e)).toList(),
        carInsights: (j['car_insights'] as List? ?? []).map((e) => CarInsight.fromJson(e)).toList(),
      );
}

// ── Vehicle history (CarFax-style) ──

class VinHistory {
  final String vin;
  final String fetchedAt;
  final VinDecode decode;
  final List<VinRecall> recalls;
  final List<VinComplaint> complaints;
  final int recallsTotal;
  final int complaintsTotal;
  final String modelLevelNote;
  final VinAuction? auction;
  final List<String> sources;
  final Map<String, String> providers;

  VinHistory({
    required this.vin,
    this.fetchedAt = '',
    required this.decode,
    this.recalls = const [],
    this.complaints = const [],
    this.recallsTotal = 0,
    this.complaintsTotal = 0,
    this.modelLevelNote = '',
    this.auction,
    this.sources = const [],
    this.providers = const {},
  });

  factory VinHistory.fromJson(Map<String, dynamic> j) => VinHistory(
        vin: j['vin'] ?? '',
        fetchedAt: j['fetched_at'] ?? '',
        decode: VinDecode.fromJson(j['decode'] ?? {}),
        recalls: (j['recalls'] as List? ?? []).map((e) => VinRecall.fromJson(e)).toList(),
        complaints: (j['complaints'] as List? ?? []).map((e) => VinComplaint.fromJson(e)).toList(),
        recallsTotal: j['recalls_total'] ?? 0,
        complaintsTotal: j['complaints_total'] ?? 0,
        modelLevelNote: j['model_level_note'] ?? '',
        auction: j['auction'] != null ? VinAuction.fromJson(j['auction']) : null,
        sources: (j['sources'] as List? ?? []).map((e) => e.toString()).toList(),
        providers: (j['providers'] as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {},
      );
}

class VinDecode {
  final String modelYear, make, model, trim, bodyClass, vehicleType, engine,
      cylinders, displacementL, fuelType, driveType, transmission, doors,
      manufacturer, plantCity, plantCountry, errorText;

  VinDecode({
    this.modelYear = '', this.make = '', this.model = '', this.trim = '',
    this.bodyClass = '', this.vehicleType = '', this.engine = '', this.cylinders = '',
    this.displacementL = '', this.fuelType = '', this.driveType = '', this.transmission = '',
    this.doors = '', this.manufacturer = '', this.plantCity = '', this.plantCountry = '',
    this.errorText = '',
  });

  String get title => [modelYear, make, model, trim].where((s) => s.isNotEmpty).join(' ');

  factory VinDecode.fromJson(Map<String, dynamic> j) => VinDecode(
        modelYear: j['model_year'] ?? '', make: j['make'] ?? '', model: j['model'] ?? '',
        trim: j['trim'] ?? '', bodyClass: j['body_class'] ?? '', vehicleType: j['vehicle_type'] ?? '',
        engine: j['engine'] ?? '', cylinders: j['cylinders'] ?? '', displacementL: j['displacement_l'] ?? '',
        fuelType: j['fuel_type'] ?? '', driveType: j['drive_type'] ?? '', transmission: j['transmission'] ?? '',
        doors: j['doors'] ?? '', manufacturer: j['manufacturer'] ?? '', plantCity: j['plant_city'] ?? '',
        plantCountry: j['plant_country'] ?? '', errorText: j['error_text'] ?? '',
      );
}

class VinRecall {
  final String campaign, component, summary, consequence, remedy, reportDate;
  VinRecall({this.campaign = '', this.component = '', this.summary = '', this.consequence = '', this.remedy = '', this.reportDate = ''});
  factory VinRecall.fromJson(Map<String, dynamic> j) => VinRecall(
        campaign: j['campaign'] ?? '', component: j['component'] ?? '', summary: j['summary'] ?? '',
        consequence: j['consequence'] ?? '', remedy: j['remedy'] ?? '', reportDate: j['report_date'] ?? '',
      );
}

class VinComplaint {
  final int odiNumber, injuries, deaths;
  final String components, summary, filedDate;
  final bool crash, fire;
  VinComplaint({this.odiNumber = 0, this.components = '', this.summary = '', this.crash = false, this.fire = false, this.injuries = 0, this.deaths = 0, this.filedDate = ''});
  factory VinComplaint.fromJson(Map<String, dynamic> j) => VinComplaint(
        odiNumber: j['odi_number'] ?? 0, components: j['components'] ?? '', summary: j['summary'] ?? '',
        crash: j['crash'] ?? false, fire: j['fire'] ?? false, injuries: j['injuries'] ?? 0,
        deaths: j['deaths'] ?? 0, filedDate: j['filed_date'] ?? '',
      );
}

class VinAuction {
  final String provider;
  final List<VinAuctionRecord> records;
  VinAuction({this.provider = '', this.records = const []});
  factory VinAuction.fromJson(Map<String, dynamic> j) => VinAuction(
        provider: j['provider'] ?? '',
        records: (j['records'] as List? ?? []).map((e) => VinAuctionRecord.fromJson(e)).toList(),
      );
}

class VinAuctionRecord {
  final String date, source, lotNumber, damage, odometer, titleType, salePrice;
  final List<String> photoUrls;
  VinAuctionRecord({this.date = '', this.source = '', this.lotNumber = '', this.damage = '', this.odometer = '', this.titleType = '', this.salePrice = '', this.photoUrls = const []});
  factory VinAuctionRecord.fromJson(Map<String, dynamic> j) => VinAuctionRecord(
        date: j['date'] ?? '', source: j['source'] ?? '', lotNumber: j['lot_number'] ?? '',
        damage: j['damage'] ?? '', odometer: j['odometer'] ?? '', titleType: j['title_type'] ?? '',
        salePrice: j['sale_price'] ?? '', photoUrls: (j['photo_urls'] as List? ?? []).map((e) => e.toString()).toList(),
      );
}
