import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../services/location_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng _pusat = LocationService.pusatYogyakarta;
  bool _memuatLokasi = true;
  Gudang? _gudangTerpilih;

  @override
  void initState() {
    super.initState();
    _muatLokasi();
  }

  Future<void> _muatLokasi() async {
    final posisi = await LocationService.posisiSaatIni();
    if (!mounted) return;
    setState(() {
      if (posisi != null) _pusat = posisi;
      _memuatLokasi = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Peta Gudang Sparepart')),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(initialCenter: _pusat, initialZoom: 11),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'id.hanggara.smartfix_praktikum',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _pusat,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.my_location,
                      color: Colors.blue,
                      size: 32,
                    ),
                  ),
                  ...LocationService.gudang.map(
                    (gudang) => Marker(
                      point: gudang.lokasi,
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () => setState(() => _gudangTerpilih = gudang),
                        child: const Icon(
                          Icons.warehouse,
                          color: Colors.teal,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (_memuatLokasi)
            const Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Chip(label: Text('Mencari lokasi GPS...')),
              ),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 220,
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFF1E1E1E),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: _gudangTerpilih == null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gudang Sparepart (DIY)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView(
                            children: LocationService.gudang.map((gudang) {
                              final jarak = LocationService.jarakMeter(
                                _pusat,
                                gudang.lokasi,
                              );
                              return ListTile(
                                title: Text(gudang.nama),
                                subtitle: Text(gudang.alamat),
                                trailing: Text(
                                  LocationService.formatJarak(jarak),
                                ),
                                onTap: () =>
                                    setState(() => _gudangTerpilih = gudang),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _gudangTerpilih!.nama,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  setState(() => _gudangTerpilih = null),
                            ),
                          ],
                        ),
                        Text(
                          '${_gudangTerpilih!.kode} • ${_gudangTerpilih!.alamat}',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Jarak dari posisimu: ${LocationService.formatJarak(LocationService.jarakMeter(_pusat, _gudangTerpilih!.lokasi))}',
                        ),
                        const Text(
                          'Perkiraan waktu tempuh: hitung dari jarak & kecepatan rata-rata 40 km/jam di dalam kota.',
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
