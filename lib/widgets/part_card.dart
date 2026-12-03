import 'package:material_ui/material_ui.dart';

import '../models/part.dart';
import '../utils/format.dart';

class PartCard extends StatelessWidget {
  final Part part;
  final VoidCallback onTap;

  const PartCard({super.key, required this.part, required this.onTap});

  Color get _warnaStatus {
    if (part.isOutOfStock) return Colors.red;
    if (part.isLowStock) return Colors.orange;
    return Colors.teal;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _warnaStatus.withValues(alpha: 0.2),
          child: Icon(Icons.memory, color: _warnaStatus),
        ),
        title: Text(
          part.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${part.category} • ${part.serialNumber}\n'
          'Nilai stok: ${formatRupiah(part.hitungNilaiTotal())}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${part.stock} pcs',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              part.statusStok,
              style: TextStyle(color: _warnaStatus, fontSize: 12),
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label;
  final String nilai;
  final IconData ikon;
  final Color warna;

  const StatCard({
    super.key,
    required this.label,
    required this.nilai,
    required this.ikon,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF262626),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF383838)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(ikon, color: warna),
          const SizedBox(height: 6),
          Text(
            nilai,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}
