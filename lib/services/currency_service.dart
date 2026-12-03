import 'dart:convert';

import 'package:http/http.dart' as http;

class CurrencyRates {
  final String base;
  final String tanggal;
  final Map<String, double> rates;

  const CurrencyRates({
    required this.base,
    required this.tanggal,
    required this.rates,
  });

  factory CurrencyRates.fromJson(Map<String, dynamic> json) {
    final rawRates = json['rates'] as Map<String, dynamic>? ?? {};
    return CurrencyRates(
      base: (json['base_code'] ?? 'USD').toString(),
      tanggal: (json['time_last_update_utc'] ?? '').toString(),
      rates: rawRates.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      ),
    );
  }

  double kurs(String kode) => rates[kode] ?? 0;

  double konversiDariIdr(double jumlahIdr, String kode) {
    final idrPerUsd = kurs('IDR');
    if (idrPerUsd == 0) return 0;
    return (jumlahIdr / idrPerUsd) * kurs(kode);
  }
}

class CurrencyService {
  static const String _url = 'https://open.er-api.com/v6/latest/USD';

  static const Map<String, double> kursCadangan = {
    'IDR': 16250,
    'EUR': 0.92,
    'GBP': 0.79,
    'AUD': 1.54,
  };

  static CurrencyRates cadangan() {
    return const CurrencyRates(
      base: 'USD',
      tanggal: 'Kurs cadangan (offline)',
      rates: kursCadangan,
    );
  }

  Future<CurrencyRates> ambilKurs() async {
    final response = await http
        .get(Uri.parse(_url))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil kurs (HTTP ${response.statusCode})');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return CurrencyRates.fromJson(json);
  }
}
