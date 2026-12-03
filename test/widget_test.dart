import 'package:flutter_test/flutter_test.dart';
import 'package:smartfix_praktikum/main.dart';
import 'package:smartfix_praktikum/models/part.dart';

void main() {
  testWidgets('Layar login tampil saat belum login', (tester) async {
    await tester.pumpWidget(const SmartFixApp());
    expect(find.text('SmartFix'), findsOneWidget);
    expect(find.text('Akun demo: teknisi / smartfix123'), findsOneWidget);
  });

  test('Model Part: setter menolak stok negatif (encapsulation)', () {
    final part = Part.create(name: 'LCD Test', category: 'LCD', stock: 5, price: 100000);
    expect(part.stock, 5);
    expect(() => part.stock = -1, throwsArgumentError);
    expect(part.hitungNilaiTotal(), 500000);
  });
}
