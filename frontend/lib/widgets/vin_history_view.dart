import 'package:flutter/material.dart';
import '../api.dart';
import '../models.dart';

/// Fetches and renders a CarFax-style vehicle history for a VIN: NHTSA decode,
/// recalls and complaints (free), plus an auction/title section that fills in
/// when a paid provider key is configured on the server.
class VinHistoryView extends StatefulWidget {
  final String vin;
  const VinHistoryView({super.key, required this.vin});

  @override
  State<VinHistoryView> createState() => _VinHistoryViewState();
}

class _VinHistoryViewState extends State<VinHistoryView> {
  VinHistory? _data;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(VinHistoryView old) {
    super.didUpdateWidget(old);
    if (old.vin != widget.vin) _load();
  }

  Future<void> _load({bool refresh = false}) async {
    setState(() { _loading = true; _error = null; });
    try {
      final d = await Api.getVinHistory(widget.vin, refresh: refresh);
      if (mounted) setState(() { _data = d; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = '$e'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _data == null) {
      return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
    }
    if (_error != null && _data == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Text('Lookup failed: $_error', style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: () => _load(refresh: true), icon: const Icon(Icons.refresh), label: const Text('Retry')),
        ]),
      );
    }
    final d = _data;
    if (d == null) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
          child: Text(d.decode.title.isNotEmpty ? d.decode.title : 'VIN ${d.vin}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        ),
        if (_loading) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        IconButton(
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh),
          onPressed: _loading ? null : () => _load(refresh: true),
        ),
      ]),
      Text('VIN ${d.vin}', style: TextStyle(color: Colors.grey[600], fontFamily: 'monospace')),
      const SizedBox(height: 16),

      _specsCard(d.decode),
      const SizedBox(height: 16),
      _auctionCard(d),
      const SizedBox(height: 16),
      _recallsCard(d),
      const SizedBox(height: 16),
      _complaintsCard(d),

      if (d.modelLevelNote.isNotEmpty) ...[
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.info_outline, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(child: Text(d.modelLevelNote, style: TextStyle(fontSize: 12, color: Colors.grey[600]))),
        ]),
      ],
      const SizedBox(height: 8),
      Text('Sources: ${d.sources.isEmpty ? "none" : d.sources.join(", ")}',
          style: TextStyle(fontSize: 11, color: Colors.grey[500])),
    ]);
  }

  Widget _sectionCard({required String title, IconData? icon, Color? iconColor, required Widget child}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (icon != null) ...[Icon(icon, size: 18, color: iconColor), const SizedBox(width: 8)],
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ]),
          const SizedBox(height: 12),
          child,
        ]),
      ),
    );
  }

  Widget _specsCard(VinDecode d) {
    final rows = <(String, String)>[
      ('Body', d.bodyClass),
      ('Type', d.vehicleType),
      ('Engine', [d.displacementL.isNotEmpty ? '${_round(d.displacementL)}L' : '', d.cylinders.isNotEmpty ? '${d.cylinders}-cyl' : '', d.engine].where((s) => s.isNotEmpty).join(' ')),
      ('Fuel', d.fuelType),
      ('Drive', d.driveType),
      ('Transmission', d.transmission),
      ('Doors', d.doors),
      ('Manufacturer', d.manufacturer),
      ('Plant', [d.plantCity, d.plantCountry].where((s) => s.isNotEmpty).join(', ')),
    ].where((r) => r.$2.trim().isNotEmpty).toList();

    return _sectionCard(
      title: 'Vehicle Specifications',
      icon: Icons.directions_car,
      iconColor: Colors.blue,
      child: rows.isEmpty
          ? const Text('No decode data available for this VIN.', style: TextStyle(color: Colors.grey))
          : Column(children: [
              for (final r in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 120, child: Text(r.$1, style: TextStyle(color: Colors.grey[600]))),
                    Expanded(child: Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w500))),
                  ]),
                ),
            ]),
    );
  }

  Widget _auctionCard(VinHistory d) {
    final a = d.auction;
    if (a != null && a.records.isNotEmpty) {
      return _sectionCard(
        title: 'Auction & Title History (${a.provider})',
        icon: Icons.gavel,
        iconColor: Colors.deepPurple,
        child: Column(children: [
          for (final rec in a.records)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${rec.source} · ${rec.date}', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text([
                  if (rec.damage.isNotEmpty) 'Damage: ${rec.damage}',
                  if (rec.titleType.isNotEmpty) 'Title: ${rec.titleType}',
                  if (rec.odometer.isNotEmpty) 'Odometer: ${rec.odometer}',
                  if (rec.salePrice.isNotEmpty) 'Sale: ${rec.salePrice}',
                ].join('  ·  ')),
              ]),
            ),
        ]),
      );
    }
    // Not configured — show an informative placeholder.
    return _sectionCard(
      title: 'Auction & Title History',
      icon: Icons.gavel,
      iconColor: Colors.grey,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.lock_outline, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        const Expanded(
          child: Text(
            'Accident, salvage/title and auction records (Copart/IAAI) require a paid data provider. '
            'Add a provider API key on the server to enable this section.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
      ]),
    );
  }

  Widget _recallsCard(VinHistory d) {
    final clean = d.recallsTotal == 0;
    return _sectionCard(
      title: 'Recalls (${d.recallsTotal})',
      icon: clean ? Icons.check_circle : Icons.warning_amber_rounded,
      iconColor: clean ? Colors.green : Colors.orange,
      child: clean
          ? const Text('No open recalls for this model.', style: TextStyle(color: Colors.grey))
          : Column(children: [
              for (final r in d.recalls)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${r.component}${r.reportDate.isNotEmpty ? '  ·  ${r.reportDate}' : ''}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    if (r.summary.isNotEmpty) Text(r.summary, style: const TextStyle(fontSize: 13)),
                    if (r.remedy.isNotEmpty) Text('Remedy: ${r.remedy}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                    if (r.campaign.isNotEmpty) Text('Campaign ${r.campaign}', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                  ]),
                ),
            ]),
    );
  }

  Widget _complaintsCard(VinHistory d) {
    final none = d.complaintsTotal == 0;
    final shown = d.complaints.length;
    return _sectionCard(
      title: 'Owner Complaints (${d.complaintsTotal})',
      icon: none ? Icons.check_circle : Icons.report_problem_outlined,
      iconColor: none ? Colors.green : Colors.red,
      child: none
          ? const Text('No complaints reported for this model.', style: TextStyle(color: Colors.grey))
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (d.complaintsTotal > shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('Showing $shown of ${d.complaintsTotal} most recent.',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ),
              for (final c in d.complaints)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(c.components, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                      if (c.crash) _chip('CRASH', Colors.red),
                      if (c.fire) _chip('FIRE', Colors.deepOrange),
                      if (c.injuries > 0) _chip('${c.injuries} inj', Colors.orange),
                      if (c.deaths > 0) _chip('${c.deaths} death', Colors.black),
                    ]),
                    if (c.summary.isNotEmpty) Text(c.summary, style: const TextStyle(fontSize: 13)),
                    if (c.filedDate.isNotEmpty) Text('Filed ${c.filedDate}', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                  ]),
                ),
            ]),
    );
  }

  Widget _chip(String label, Color color) => Container(
        margin: const EdgeInsets.only(left: 4),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
        child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
      );

  String _round(String displacement) {
    final v = double.tryParse(displacement);
    return v == null ? displacement : v.toStringAsFixed(1);
  }
}
