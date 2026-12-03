abstract class Pengguna {
  final String id;
  final String nama;
  final String username;

  const Pengguna({
    required this.id,
    required this.nama,
    required this.username,
  });

  String get peran;
  String sapaan();
}

class Teknisi extends Pengguna {
  final String spesialisasi;
  final String stasiun;

  const Teknisi({
    required super.id,
    required super.nama,
    required super.username,
    this.spesialisasi = 'Perangkat Keras Utama',
    this.stasiun = 'Stasiun 4',
  });

  @override
  String get peran => 'Teknisi';

  @override
  String sapaan() => 'Halo, $nama ($peran • $stasiun)';
}
