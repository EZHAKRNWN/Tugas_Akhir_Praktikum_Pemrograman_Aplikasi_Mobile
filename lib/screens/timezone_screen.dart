import 'package:material_ui/material_ui.dart';

class TimezoneScreen extends StatelessWidget {
  static const List<_Zona> _zona = [
    _Zona('WIB (Jakarta)', 7, 'Jam kerja supplier: 08.00–17.00'),
    _Zona('WITA (Makassar)', 8, 'Jam kerja supplier: 08.00–17.00'),
    _Zona('WIT (Jayapura)', 9, 'Jam kerja supplier: 08.00–17.00'),
    _Zona('London', 0, 'Perhatikan BST (UTC+1) saat musim panas'),
    _Zona('Beijing', 8, 'Pemasok komponen: 09.00–18.00'),
    _Zona('Tokyo', 9, 'Pemasok komponen: 09.00–18.00'),
  ];

  const TimezoneScreen({super.key});

  String _jam(DateTime utc, int offsetJam) {
    final lokal = utc.add(Duration(hours: offsetJam));
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(lokal.hour)}:${dua(lokal.minute)}:${dua(lokal.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zona Waktu & Jam Kerja')),
      body: StreamBuilder<DateTime>(
        stream: Stream.periodic(
          const Duration(seconds: 1),
          (_) => DateTime.now().toUtc(),
        ),
        builder: (context, snapshot) {
          final utc = snapshot.data ?? DateTime.now().toUtc();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: _zona.map((zona) {
                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.access_time,
                      color: Color(0xFF14B8A6),
                    ),
                    title: Text(
                      zona.nama,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(zona.catatan),
                    trailing: Text(
                      _jam(utc, zona.offsetJam),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}

class _Zona {
  final String nama;
  final int offsetJam;
  final String catatan;

  const _Zona(this.nama, this.offsetJam, this.catatan);
}
