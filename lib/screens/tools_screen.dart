import 'package:material_ui/material_ui.dart';

import 'currency_screen.dart';
import 'diagnosis_screen.dart';
import 'map_screen.dart';
import 'timezone_screen.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alat = <_Alat>[
      _Alat(
        'Konverter Kurs',
        'Kurs live dari API publik',
        Icons.currency_exchange,
        () => const CurrencyScreen(),
      ),
      _Alat(
        'Zona Waktu',
        'WIB, WITA, WIT & dunia',
        Icons.access_time,
        () => const TimezoneScreen(),
      ),
      _Alat(
        'Peta Gudang',
        'Lokasi gudang & jarak (LBS)',
        Icons.map,
        () => const MapScreen(),
      ),
      _Alat(
        'Panduan Diagnosa',
        'Langkah cek kerusakan (lokal)',
        Icons.medical_services,
        () => const DiagnosisScreen(),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Alat')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(12),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: alat.map((item) {
          return InkWell(
            onTap: () {
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => item.bangun()));
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF262626),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF383838)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.ikon, size: 40, color: const Color(0xFF14B8A6)),
                  const SizedBox(height: 12),
                  Text(
                    item.judul,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.deskripsi,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Alat {
  final String judul;
  final String deskripsi;
  final IconData ikon;
  final Widget Function() bangun;

  const _Alat(this.judul, this.deskripsi, this.ikon, this.bangun);
}
