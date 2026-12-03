import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class Gudang {
  final String kode;
  final String nama;
  final String alamat;
  final LatLng lokasi;

  const Gudang({
    required this.kode,
    required this.nama,
    required this.alamat,
    required this.lokasi,
  });
}

class LocationService {
  static const LatLng pusatYogyakarta = LatLng(-7.7956, 110.3695);

  static const List<Gudang> gudang = [
    Gudang(
      kode: 'GDG-01',
      nama: 'Gudang Sleman',
      alamat: 'Jl. Magelang, Sleman',
      lokasi: LatLng(-7.7167, 110.3556),
    ),
    Gudang(
      kode: 'GDG-02',
      nama: 'Gudang Kota Yogyakarta',
      alamat: 'Jl. Malioboro, Yogyakarta',
      lokasi: LatLng(-7.7928, 110.3658),
    ),
    Gudang(
      kode: 'GDG-03',
      nama: 'Gudang Bantul',
      alamat: 'Jl. Parangtritis, Bantul',
      lokasi: LatLng(-7.8750, 110.3267),
    ),
    Gudang(
      kode: 'GDG-04',
      nama: 'Gudang Gunungkidul',
      alamat: 'Jl. Wonosari, Gunungkidul',
      lokasi: LatLng(-7.9667, 110.6000),
    ),
    Gudang(
      kode: 'GDG-05',
      nama: 'Gudang Kulon Progo',
      alamat: 'Jl. Wates, Kulon Progo',
      lokasi: LatLng(-7.8667, 110.1667),
    ),
    Gudang(
      kode: 'GDG-06',
      nama: 'Gudang Kaliurang',
      alamat: 'Jl. Kaliurang, Sleman',
      lokasi: LatLng(-7.6000, 110.4167),
    ),
  ];

  static Future<LatLng?> posisiSaatIni() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 10));
      return LatLng(position.latitude, position.longitude);
    } catch (_) {
      return null;
    }
  }

  static double jarakMeter(LatLng dari, LatLng ke) {
    return Geolocator.distanceBetween(
      dari.latitude,
      dari.longitude,
      ke.latitude,
      ke.longitude,
    );
  }

  static String formatJarak(double meter) {
    if (meter < 1000) return '${meter.toStringAsFixed(0)} m';
    return '${(meter / 1000).toStringAsFixed(1)} km';
  }
}
