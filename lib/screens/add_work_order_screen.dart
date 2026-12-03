import 'package:material_ui/material_ui.dart';

import '../models/part.dart';
import '../models/work_order.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';

class AddWorkOrderScreen extends StatefulWidget {
  final List<Part> parts;

  const AddWorkOrderScreen({super.key, required this.parts});

  @override
  State<AddWorkOrderScreen> createState() => _AddWorkOrderScreenState();
}

class _AddWorkOrderScreenState extends State<AddWorkOrderScreen> {
  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _modelController = TextEditingController();
  final _keluhanController = TextEditingController();
  final _biayaController = TextEditingController(text: '0');
  final Map<String, int> _jumlahDipilih = {};
  String? _pesanError;

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    _modelController.dispose();
    _keluhanController.dispose();
    _biayaController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final nama = _namaController.text.trim();
    final model = _modelController.text.trim();
    final keluhan = _keluhanController.text.trim();
    final biaya = double.tryParse(_biayaController.text.trim()) ?? 0;
    if (nama.isEmpty || model.isEmpty || keluhan.isEmpty) {
      setState(
        () => _pesanError =
            'Nama pelanggan, model perangkat, dan keluhan wajib diisi.',
      );
      return;
    }
    final items = _jumlahDipilih.entries.where((e) => e.value > 0).map((e) {
      final part = widget.parts.firstWhere((p) => p.id == e.key);
      return WorkOrderItem(
        partId: part.id,
        partName: part.name,
        quantity: e.value,
        priceAtOrder: part.price,
      );
    }).toList();
    final wo = WorkOrder.create(
      customerName: nama,
      customerPhone: _teleponController.text.trim(),
      deviceModel: model,
      deviceIssue: keluhan,
      estimatedCost: biaya,
      items: items,
    );
    await WorkOrderRepository().simpan(wo);
    try {
      await NotificationService().jadwalkanPengingatTiket(wo);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tiket tersimpan, tetapi pengingat gagal dijadwalkan: $error',
          ),
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Tiket Perbaikan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Pelanggan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _teleponController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'No. Telepon (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _modelController,
              decoration: const InputDecoration(
                labelText: 'Model Perangkat',
                hintText: 'mis. iPhone 13',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _keluhanController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Keluhan / Kerusakan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _biayaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Estimasi Biaya (Rp)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Part yang dipakai',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            ...widget.parts.map((part) {
              final jumlah = _jumlahDipilih[part.id] ?? 0;
              return Card(
                child: ListTile(
                  title: Text(part.name),
                  subtitle: Text('Stok: ${part.stock} pcs'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: jumlah > 0
                            ? () => setState(
                                () => _jumlahDipilih[part.id] = jumlah - 1,
                              )
                            : null,
                      ),
                      Text('$jumlah'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: jumlah < part.stock
                            ? () => setState(
                                () => _jumlahDipilih[part.id] = jumlah + 1,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              );
            }),
            if (_pesanError != null) ...[
              const SizedBox(height: 12),
              Text(_pesanError!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _simpan,
                child: const Text('Simpan Tiket'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
