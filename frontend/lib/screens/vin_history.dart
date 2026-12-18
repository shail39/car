import 'package:flutter/material.dart';
import '../widgets/vin_history_view.dart';

/// Standalone VIN lookup: type any VIN and see its CarFax-style history.
class VinHistoryScreen extends StatefulWidget {
  const VinHistoryScreen({super.key});

  @override
  State<VinHistoryScreen> createState() => _VinHistoryScreenState();
}

class _VinHistoryScreenState extends State<VinHistoryScreen> {
  final _ctrl = TextEditingController();
  String? _vin;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _search() {
    final v = _ctrl.text.trim().toUpperCase();
    if (v.length < 11) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a full VIN (11–17 characters)')));
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _vin = v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Vehicle History', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          Text('Look up any VIN for specs, recalls, complaints and (with a provider key) auction/title history',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                textCapitalization: TextCapitalization.characters,
                onSubmitted: (_) => _search(),
                decoration: const InputDecoration(
                  labelText: 'VIN',
                  hintText: 'e.g. 1HGCM82633A004352',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(onPressed: _search, icon: const Icon(Icons.manage_search), label: const Text('Look Up')),
          ]),
          const SizedBox(height: 20),
          if (_vin == null)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Column(children: [
                  Icon(Icons.history, size: 56, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  Text('Enter a VIN above to see its history', style: TextStyle(color: Colors.grey[600])),
                ]),
              ),
            )
          else
            VinHistoryView(key: ValueKey(_vin), vin: _vin!),
        ]),
      ),
    );
  }
}
