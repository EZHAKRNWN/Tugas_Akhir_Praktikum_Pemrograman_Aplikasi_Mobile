import 'package:material_ui/material_ui.dart';

import '../models/part.dart';
import '../models/work_order.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';
import '../utils/format.dart';
import 'add_work_order_screen.dart';

class RepairScreen extends StatefulWidget {
  const RepairScreen({super.key});

  @override
  State<RepairScreen> createState() => _RepairScreenState();
}

class _RepairScreenState extends State<RepairScreen> {
  final _repo = WorkOrderRepository();
  final _partRepo = PartRepository();
  List<WorkOrder> _tiket = [];
  List<Part> _parts = [];
  WorkOrderStatus? _filter;

  List<WorkOrder> get _tiketTersaring {
    if (_filter == null) return _tiket;
    return _tiket.where((t) => t.status == _filter).toList();
  }

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final tiket = await _repo.ambilSemua();
    final parts = await _partRepo.ambilSemua();
    if (!mounted) return;
    setState(() {
      _tiket = tiket;
      _parts = parts;
    });
  }

  Future<void> _ubahStatus(WorkOrder wo, WorkOrderStatus status) async {
    await _repo.simpan(wo.copyWith(status: status));
    if (status != WorkOrderStatus.pending) {
      await NotificationService().batalkanPengingatTiket(wo);
    }
    await _muatData();
  }

  Future<void> _selesaikan(WorkOrder wo) async {
    final berhasil = await _repo.selesaikanTiket(wo);
    if (!mounted) return;
    if (berhasil) {
      await NotificationService().batalkanPengingatTiket(wo);
      await NotificationService().tiketSelesai(wo);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${wo.woNumber} selesai, stok terpotong.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok part tidak cukup untuk tiket ini.')),
      );
    }
    await _muatData();
  }

  Color _warnaStatus(WorkOrderStatus status) {
    switch (status) {
      case WorkOrderStatus.pending:
        return Colors.orange;
      case WorkOrderStatus.inProgress:
        return Colors.blue;
      case WorkOrderStatus.completed:
        return Colors.teal;
      case WorkOrderStatus.cancelled:
        return Colors.red;
    }
  }

  Widget _chipFilter(WorkOrderStatus? status, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == status,
        onSelected: (_) => setState(() => _filter = status),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tiket = _tiketTersaring;
    return Scaffold(
      appBar: AppBar(title: const Text('Perbaikan')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _chipFilter(null, 'Semua'),
                _chipFilter(WorkOrderStatus.pending, 'Menunggu'),
                _chipFilter(WorkOrderStatus.inProgress, 'Dikerjakan'),
                _chipFilter(WorkOrderStatus.completed, 'Selesai'),
              ],
            ),
          ),
          Expanded(
            child: tiket.isEmpty
                ? const Center(child: Text('Belum ada tiket perbaikan.'))
                : ListView.builder(
                    itemCount: tiket.length,
                    itemBuilder: (context, index) {
                      final wo = tiket[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: ExpansionTile(
                          title: Text(
                            wo.woNumber,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${wo.deviceModel} • ${wo.customerName}\n${wo.deviceIssue}',
                          ),
                          trailing: Chip(
                            label: Text(
                              wo.status.label,
                              style: const TextStyle(fontSize: 11),
                            ),
                            backgroundColor: _warnaStatus(wo.status)
                                .withValues(alpha: 0.2),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Estimasi: ${formatRupiah(wo.estimatedCost)}',
                                  ),
                                  Text(
                                    'Biaya part: ${formatRupiah(wo.totalBiayaPart)}',
                                  ),
                                  ...wo.items.map(
                                    (item) => Text(
                                      '• ${item.partName} x${item.quantity}',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Dibuat: ${formatTanggal(wo.createdAt)}',
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      if (wo.status == WorkOrderStatus.pending)
                                        ElevatedButton(
                                          onPressed: () => _ubahStatus(
                                            wo,
                                            WorkOrderStatus.inProgress,
                                          ),
                                          child: const Text('Mulai Kerjakan'),
                                        ),
                                      if (wo.status ==
                                          WorkOrderStatus.inProgress) ...[
                                        ElevatedButton(
                                          onPressed: () => _selesaikan(wo),
                                          child: const Text('Selesaikan'),
                                        ),
                                      ],
                                      const SizedBox(width: 8),
                                      if (wo.status !=
                                          WorkOrderStatus.completed)
                                        TextButton(
                                          onPressed: () => _ubahStatus(
                                            wo,
                                            WorkOrderStatus.cancelled,
                                          ),
                                          child: const Text('Batalkan'),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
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
            MaterialPageRoute(
              builder: (_) => AddWorkOrderScreen(parts: _parts),
            ),
          );
          if (berhasil == true) await _muatData();
        },
        tooltip: 'Buat Tiket',
        child: const Icon(Icons.add),
      ),
    );
  }
}
