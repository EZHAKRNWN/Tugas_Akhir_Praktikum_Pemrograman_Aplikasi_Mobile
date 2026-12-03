abstract class BaseModel {
  const BaseModel();

  String get id;

  Map<String, dynamic> toJson();

  String ringkasan();
}

abstract class ItemInventaris extends BaseModel {
  double hitungNilaiTotal();
}

abstract class Repository<T extends BaseModel> {
  Future<List<T>> ambilSemua();
  Future<T?> ambil(String id);
  Future<void> simpan(T item);
  Future<void> hapus(String id);
}
