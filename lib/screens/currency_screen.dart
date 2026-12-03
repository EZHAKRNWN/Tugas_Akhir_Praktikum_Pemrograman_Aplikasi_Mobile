import 'package:material_ui/material_ui.dart';

import '../services/currency_service.dart';
import '../utils/format.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final _jumlahController = TextEditingController(text: '850000');
  final _service = CurrencyService();
  CurrencyRates? _rates;
  bool _live = false;
  bool _loading = true;
  String _target = 'USD';

  @override
  void initState() {
    super.initState();
    _muatKurs();
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    super.dispose();
  }

  Future<void> _muatKurs() async {
    setState(() => _loading = true);
    try {
      final rates = await _service.ambilKurs();
      if (!mounted) return;
      setState(() {
        _rates = rates;
        _live = true;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _rates = CurrencyService.cadangan();
        _live = false;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final jumlah = double.tryParse(_jumlahController.text.trim()) ?? 0;
    final hasil = _rates?.konversiDariIdr(jumlah, _target) ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Konverter Kurs'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _muatKurs),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    label: Text(
                      _live ? 'Live API (USD)' : 'Kurs Cadangan (offline)',
                    ),
                    backgroundColor: (_live ? Colors.teal : Colors.orange)
                        .withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _jumlahController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah (Rp)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _target,
                    decoration: const InputDecoration(
                      labelText: 'Konversi ke',
                      border: OutlineInputBorder(),
                    ),
                    items: const ['USD', 'EUR', 'GBP', 'AUD']
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _target = value);
                    },
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF262626),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${formatRupiah(jumlah)} =',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        Text(
                          '${hasil.toStringAsFixed(2)} $_target',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_rates != null)
                          Text(
                            '1 USD = ${formatRupiah(_rates!.kurs('IDR'))} • ${_rates!.tanggal}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
