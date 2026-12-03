import 'package:material_ui/material_ui.dart';

class DiagnosisScreen extends StatelessWidget {
  static const Map<String, _Panduan> _panduan = {
    'Layar retak / sentuhan tidak responsif': _Panduan(
      langkah: [
        'Periksa retakan: hanya kaca luar atau sampai LCD (garis warna / tinta bocor)?',
        'Uji digitizer: geser di semua sisi layar, catat area yang mati.',
        'Jika hanya kaca retak dan sentuhan normal, cukup ganti kaca; jika LCD bocor, ganti 1 set LCD.',
      ],
      kategoriPart: 'LCD',
    ),
    'Baterai cepat habis / menggelembung': _Panduan(
      langkah: [
        'Periksa fisik baterai: menggelembung atau tidak.',
        'Cek battery health di pengaturan; di bawah 80% disarankan ganti.',
        'Pastikan charger asli; charger palsu mempercepat kerusakan baterai.',
      ],
      kategoriPart: 'Baterai',
    ),
    'Tidak bisa mengisi daya': _Panduan(
      langkah: [
        'Bersihkan port charger dari debu.',
        'Coba kabel dan charger lain yang sudah terbukti bagus.',
        'Jika tetap tidak masuk, periksa flexible charger / IC power.',
      ],
      kategoriPart: 'Flexible Charger',
    ),
    'Kamera buram / tidak fokus': _Panduan(
      langkah: [
        'Bersihkan lensa luar dan periksa goresan.',
        'Uji kamera depan dan belakang secara terpisah.',
        'Jika satu kamera saja bermasalah, ganti modul kamera tersebut.',
      ],
      kategoriPart: 'Kamera',
    ),
    'HP mati total / tidak mau menyala': _Panduan(
      langkah: [
        'Coba charger lain minimal 15 menit.',
        'Ukur tegangan baterai dengan multimeter bila tersedia.',
        'Jika baterai normal tetapi tetap mati, lanjut ke pemeriksaan IC power oleh teknisi.',
      ],
      kategoriPart: 'IC Power',
    ),
  };

  const DiagnosisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan Diagnosa')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _panduan.entries.map((entry) {
          return Card(
            child: ExpansionTile(
              title: Text(
                entry.key,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Part terkait: ${entry.value.kategoriPart}'),
              children: entry.value.langkah
                  .map(
                    (langkah) => ListTile(
                      leading: const Icon(
                        Icons.check_circle_outline,
                        color: Color(0xFF14B8A6),
                      ),
                      title: Text(langkah),
                    ),
                  )
                  .toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Panduan {
  final List<String> langkah;
  final String kategoriPart;

  const _Panduan({required this.langkah, required this.kategoriPart});
}
