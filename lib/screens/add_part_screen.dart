import 'package:material_ui/material_ui.dart';

import '../models/part.dart';
import '../services/hive_service.dart';

class AddPartScreen extends StatefulWidget {
  const AddPartScreen({super.key});

  @override
  State<AddPartScreen> createState() => _AddPartScreenState();
}

class _AddPartScreenState extends State<AddPartScreen> {
  final _namaController = TextEditingController();
  final _stokController = TextEditingController(text: '1');
  final _hargaController = TextEditingController(text: '100000');
  String _kategori = KategoriPart.values.first;
  String? _pesanError;

  @override
  void dispose() {
    _namaController.dispose();
    _stokController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final nama = _namaController.text.trim();
    final stok = int.tryParse(_stokController.text.trim());
    final harga = double.tryParse(_hargaController.text.trim());
    if (nama.isEmpty || stok == null || harga == null) {
      setState(
        () => _pesanError =
            'Isi nama, stok (angka), dan harga (angka) dengan benar.',
      );
      return;
    }
    try {
      final part = Part.create(
        name: nama,
        category: _kategori,
        stock: stok,
        price: harga,
      );
      await PartRepository().simpan(part);
    } on ArgumentError catch (e) {
      setState(() => _pesanError = e.message);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Part')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Part',
                hintText: 'mis. LCD iPhone 13',
                prefixIcon: Icon(Icons.memory),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: KategoriPart.values
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _kategori = value);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _stokController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stok (pcs)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _hargaController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga (Rp)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            if (_pesanError != null) ...[
              const SizedBox(height: 12),
              Text(_pesanError!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _simpan,
                child: const Text('Simpan Part'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
