String formatRupiah(double nilai) {
  final bulat = nilai.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < bulat.length; i++) {
    final dariBelakang = bulat.length - i;
    buffer.write(bulat[i]);
    if (dariBelakang > 1 && dariBelakang % 3 == 1) buffer.write('.');
  }
  return 'Rp$buffer';
}

String formatTanggal(DateTime tanggal) {
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${dua(tanggal.day)}/${dua(tanggal.month)}/${tanggal.year} '
      '${dua(tanggal.hour)}:${dua(tanggal.minute)}';
}
