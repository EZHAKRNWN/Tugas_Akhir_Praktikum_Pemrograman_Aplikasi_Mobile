import 'package:material_ui/material_ui.dart';

import '../models/part.dart';
import '../services/hive_service.dart';
import '../utils/format.dart';

class PartDetailScreen extends StatefulWidget {
  final Part part;

  const PartDetailScreen({super.key, required this.part});

  @override
  State<PartDetailScreen> createState() => _PartDetailScreenState();
}

class _PartDetailScreenState extends State<PartDetailScreen> {
  Future<void> _hapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Part?'),
        content: Text('Part ${widget.part.name} akan dihapus dari inventaris.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin == true && mounted) {
      await PartRepository().hapus(widget.part.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(nilai, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final part = widget.part;
    return Scaffold(
      appBar: AppBar(title: Text(part.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF262626),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/smartfix_logo.png',
                      width: 96,
                      height: 96,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.memory,
                        size: 80,
                        color: Color(0xFF14B8A6),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: part.isOutOfStock
                          ? Colors.red
                          : part.isLowStock
                          ? Colors.orange
                          : Colors.teal,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(part.statusStok),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              part.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _baris('Nomor Seri', part.serialNumber),
            _baris('Kategori', part.category),
            _baris('Stok', '${part.stock} pcs (min. ${part.minStock})'),
            _baris('Harga Satuan', formatRupiah(part.price)),
            _baris('Nilai Total Stok', formatRupiah(part.hitungNilaiTotal())),
            const SizedBox(height: 8),
            Text(part.ringkasan(), style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _hapus,
                icon: const Icon(Icons.delete),
                label: const Text('Hapus Part'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
