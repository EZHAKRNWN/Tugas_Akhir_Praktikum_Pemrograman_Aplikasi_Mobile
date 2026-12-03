import 'package:material_ui/material_ui.dart';

import '../models/part.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';
import '../utils/format.dart';
import '../widgets/part_card.dart';
import 'add_part_screen.dart';
import 'part_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _repo = PartRepository();
  final _searchController = TextEditingController();
  List<Part> _semuaPart = [];
  String _kategoriTerpilih = 'Semua';
  bool _loading = true;

  List<Part> get _partTersaring {
    final kata = _searchController.text.trim().toLowerCase();
    return _semuaPart.where((part) {
      final cocokKategori =
          _kategoriTerpilih == 'Semua' || part.category == _kategoriTerpilih;
      final cocokKata =
          kata.isEmpty ||
          part.name.toLowerCase().contains(kata) ||
          part.serialNumber.toLowerCase().contains(kata);
      return cocokKategori && cocokKata;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    final parts = await _repo.ambilSemua();
    if (!mounted) return;
    setState(() {
      _semuaPart = parts;
      _loading = false;
    });
    final kritis = parts.where((p) => p.isLowStock || p.isOutOfStock).toList();
    if (kritis.isNotEmpty) {
      await NotificationService().peringatanStokMenipis(kritis.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tersaring = _partTersaring;
    final total = _semuaPart.length;
    final menipis = _semuaPart.where((p) => p.isLowStock).length;
    final habis = _semuaPart.where((p) => p.isOutOfStock).length;
    final nilaiTotal = _semuaPart.fold(
      0.0,
      (sum, p) => sum + p.hitungNilaiTotal(),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Dasbor Inventaris')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Cari part / nomor seri',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: ['Semua', ...KategoriPart.values].map((kategori) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(kategori),
                          selected: _kategoriTerpilih == kategori,
                          onSelected: (_) {
                            setState(() => _kategoriTerpilih = kategori);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.9,
                    children: [
                      StatCard(
                        label: 'Total Part',
                        nilai: '$total',
                        ikon: Icons.inventory,
                        warna: Colors.teal,
                      ),
                      StatCard(
                        label: 'Stok Menipis',
                        nilai: '$menipis',
                        ikon: Icons.warning,
                        warna: Colors.orange,
                      ),
                      StatCard(
                        label: 'Stok Habis',
                        nilai: '$habis',
                        ikon: Icons.error,
                        warna: Colors.red,
                      ),
                      StatCard(
                        label: 'Nilai Stok',
                        nilai: formatRupiah(nilaiTotal),
                        ikon: Icons.attach_money,
                        warna: Colors.green,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: tersaring.isEmpty
                      ? const Center(child: Text('Tidak ada part yang cocok.'))
                      : ListView.builder(
                          itemCount: tersaring.length,
                          itemBuilder: (context, index) {
                            final part = tersaring[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              child: PartCard(
                                part: part,
                                onTap: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PartDetailScreen(part: part),
                                    ),
                                  );
                                  await _muatData();
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final berhasil = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const AddPartScreen()),
          );
          if (berhasil == true) await _muatData();
        },
        tooltip: 'Tambah Part',
        child: const Icon(Icons.add),
      ),
    );
  }
}
