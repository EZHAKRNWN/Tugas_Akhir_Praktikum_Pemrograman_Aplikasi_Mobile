import 'package:hive/hive.dart';

import 'base_model.dart';

class KategoriPart {
  static const List<String> values = [
    'LCD',
    'Baterai',
    'Flexible Charger',
    'Kamera',
    'IC Power',
  ];
}

class Part extends ItemInventaris {
  @override
  final String id;
  final String serialNumber;
  final String name;
  final String category;
  final int minStock;

  int _stock;
  double _price;

  Part({
    required this.id,
    required this.serialNumber,
    required this.name,
    required this.category,
    required int stock,
    required double price,
    this.minStock = 3,
  }) : _stock = stock < 0 ? 0 : stock,
       _price = price < 0 ? 0 : price;

  Part.create({
    required this.name,
    required this.category,
    required int stock,
    required double price,
    this.minStock = 3,
  }) : id = DateTime.now().millisecondsSinceEpoch.toString(),
       serialNumber =
           'SN-${category.length >= 4 ? category.substring(0, 4).toUpperCase() : category.toUpperCase()}-${DateTime.now().millisecondsSinceEpoch % 100000}',
       _stock = stock < 0 ? 0 : stock,
       _price = price < 0 ? 0 : price;

  factory Part.fromJson(Map<String, dynamic> json) {
    return Part(
      id: (json['id'] ?? '').toString(),
      serialNumber: (json['serial_number'] ?? json['serialNumber'] ?? '')
          .toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? 'LCD').toString(),
      stock: (json['stock_quantity'] ?? json['stock'] ?? 0) is num
          ? ((json['stock_quantity'] ?? json['stock'] ?? 0) as num).toInt()
          : int.tryParse(
                  (json['stock_quantity'] ?? json['stock'] ?? '0').toString(),
                ) ??
                0,
      price: (json['base_price_idr'] ?? json['price'] ?? 0) is num
          ? ((json['base_price_idr'] ?? json['price'] ?? 0) as num).toDouble()
          : double.tryParse(
                  (json['base_price_idr'] ?? json['price'] ?? '0').toString(),
                ) ??
                0,
      minStock: (json['min_stock_level'] ?? json['minStock'] ?? 3) is num
          ? ((json['min_stock_level'] ?? json['minStock'] ?? 3) as num).toInt()
          : 3,
    );
  }

  int get stock => _stock;
  set stock(int value) {
    if (value < 0) throw ArgumentError('Stok tidak boleh negatif.');
    _stock = value;
  }

  double get price => _price;
  set price(double value) {
    if (value < 0) throw ArgumentError('Harga tidak boleh negatif.');
    _price = value;
  }

  bool get isLowStock => _stock > 0 && _stock <= minStock;
  bool get isOutOfStock => _stock == 0;

  String get statusStok {
    if (isOutOfStock) return 'Habis';
    if (isLowStock) return 'Menipis';
    return 'Tersedia';
  }

  Part copyWith({int? stock, double? price, String? name, String? category}) {
    return Part(
      id: id,
      serialNumber: serialNumber,
      name: name ?? this.name,
      category: category ?? this.category,
      stock: stock ?? _stock,
      price: price ?? _price,
      minStock: minStock,
    );
  }

  @override
  double hitungNilaiTotal() => _stock * _price;

  @override
  String ringkasan() => '$name • $category • stok $_stock';

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'serial_number': serialNumber,
    'name': name,
    'category': category,
    'stock': _stock,
    'price': _price,
    'min_stock_level': minStock,
  };
}

class PartAdapter extends TypeAdapter<Part> {
  @override
  final int typeId = 0;

  @override
  Part read(BinaryReader reader) {
    return Part(
      id: reader.readString(),
      serialNumber: reader.readString(),
      name: reader.readString(),
      category: reader.readString(),
      stock: reader.readInt(),
      price: reader.readDouble(),
      minStock: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Part obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.serialNumber);
    writer.writeString(obj.name);
    writer.writeString(obj.category);
    writer.writeInt(obj.stock);
    writer.writeDouble(obj.price);
    writer.writeInt(obj.minStock);
  }
}
