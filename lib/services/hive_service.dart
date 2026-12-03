import 'package:hive_flutter/hive_flutter.dart';

import '../models/base_model.dart';
import '../models/part.dart';
import '../models/work_order.dart';

class HiveService {
  static const String partBoxName = 'parts';
  static const String workOrderBoxName = 'work_orders';

  static Box<Part> get partBox => Hive.box<Part>(partBoxName);
  static Box<WorkOrder> get workOrderBox =>
      Hive.box<WorkOrder>(workOrderBoxName);

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(PartAdapter());
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(WorkOrderItemAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(WorkOrderAdapter());
    }
    await Hive.openBox<Part>(partBoxName);
    await Hive.openBox<WorkOrder>(workOrderBoxName);
    await _seedJikaKosong();
  }

  static Future<void> _seedJikaKosong() async {
    if (partBox.isEmpty) {
      final seed = <Part>[
        Part(
          id: 'p1',
          serialNumber: 'SN-LCD-10001',
          name: 'LCD iPhone 13',
          category: 'LCD',
          stock: 12,
          price: 850000,
        ),
        Part(
          id: 'p2',
          serialNumber: 'SN-LCD-10002',
          name: 'LCD Samsung A54',
          category: 'LCD',
          stock: 8,
          price: 620000,
        ),
        Part(
          id: 'p3',
          serialNumber: 'SN-BAT-10003',
          name: 'Baterai iPhone 12',
          category: 'Baterai',
          stock: 3,
          price: 320000,
        ),
        Part(
          id: 'p4',
          serialNumber: 'SN-BAT-10004',
          name: 'Baterai Xiaomi Redmi Note 12',
          category: 'Baterai',
          stock: 15,
          price: 180000,
        ),
        Part(
          id: 'p5',
          serialNumber: 'SN-FLE-10005',
          name: 'Flexible Charger iPhone 11',
          category: 'Flexible Charger',
          stock: 6,
          price: 150000,
        ),
        Part(
          id: 'p6',
          serialNumber: 'SN-FLE-10006',
          name: 'Flexible Charger Oppo A78',
          category: 'Flexible Charger',
          stock: 2,
          price: 120000,
        ),
        Part(
          id: 'p7',
          serialNumber: 'SN-KAM-10007',
          name: 'Kamera Belakang iPhone 13',
          category: 'Kamera',
          stock: 5,
          price: 950000,
        ),
        Part(
          id: 'p8',
          serialNumber: 'SN-KAM-10008',
          name: 'Kamera Depan Samsung A54',
          category: 'Kamera',
          stock: 9,
          price: 280000,
        ),
        Part(
          id: 'p9',
          serialNumber: 'SN-ICP-10009',
          name: 'IC Power iPhone X',
          category: 'IC Power',
          stock: 4,
          price: 450000,
        ),
        Part(
          id: 'p10',
          serialNumber: 'SN-ICP-10010',
          name: 'IC Power Vivo Y27',
          category: 'IC Power',
          stock: 0,
          price: 380000,
        ),
        Part(
          id: 'p11',
          serialNumber: 'SN-LCD-10011',
          name: 'LCD Xiaomi Poco X5',
          category: 'LCD',
          stock: 7,
          price: 540000,
        ),
        Part(
          id: 'p12',
          serialNumber: 'SN-BAT-10012',
          name: 'Baterai Samsung A14',
          category: 'Baterai',
          stock: 20,
          price: 165000,
        ),
      ];
      for (final part in seed) {
        await partBox.put(part.id, part);
      }
    }
    if (workOrderBox.isEmpty) {
      final now = DateTime.now();
      final seed = <WorkOrder>[
        WorkOrder(
          id: 'wo1',
          woNumber: 'WO-SF-2026-0001',
          customerName: 'Andi Pratama',
          customerPhone: '081234567890',
          deviceModel: 'iPhone 13',
          deviceIssue: 'Layar retak, sentuhan tidak responsif',
          estimatedCost: 850000,
          status: WorkOrderStatus.pending,
          items: const [
            WorkOrderItem(
              partId: 'p1',
              partName: 'LCD iPhone 13',
              quantity: 1,
              priceAtOrder: 850000,
            ),
          ],
          createdAt: now.subtract(const Duration(days: 1)),
        ),
        WorkOrder(
          id: 'wo2',
          woNumber: 'WO-SF-2026-0002',
          customerName: 'Siti Rahma',
          customerPhone: '081298765432',
          deviceModel: 'Xiaomi Redmi Note 12',
          deviceIssue: 'Baterai cepat habis dan menggelembung',
          estimatedCost: 180000,
          status: WorkOrderStatus.inProgress,
          items: const [
            WorkOrderItem(
              partId: 'p4',
              partName: 'Baterai Xiaomi Redmi Note 12',
              quantity: 1,
              priceAtOrder: 180000,
            ),
          ],
          createdAt: now.subtract(const Duration(hours: 5)),
        ),
        WorkOrder(
          id: 'wo3',
          woNumber: 'WO-SF-2026-0003',
          customerName: 'Budi Santoso',
          customerPhone: '085712345678',
          deviceModel: 'Samsung A54',
          deviceIssue: 'Kamera belakang buram',
          estimatedCost: 280000,
          status: WorkOrderStatus.completed,
          items: const [
            WorkOrderItem(
              partId: 'p8',
              partName: 'Kamera Depan Samsung A54',
              quantity: 1,
              priceAtOrder: 280000,
            ),
          ],
          createdAt: now.subtract(const Duration(days: 2)),
        ),
      ];
      for (final wo in seed) {
        await workOrderBox.put(wo.id, wo);
      }
    }
  }
}

class PartRepository extends Repository<Part> {
  @override
  Future<List<Part>> ambilSemua() async => HiveService.partBox.values.toList();

  @override
  Future<Part?> ambil(String id) async => HiveService.partBox.get(id);

  @override
  Future<void> simpan(Part item) async =>
      HiveService.partBox.put(item.id, item);

  @override
  Future<void> hapus(String id) async => HiveService.partBox.delete(id);
}

class WorkOrderRepository extends Repository<WorkOrder> {
  @override
  Future<List<WorkOrder>> ambilSemua() async =>
      HiveService.workOrderBox.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<WorkOrder?> ambil(String id) async => HiveService.workOrderBox.get(id);

  @override
  Future<void> simpan(WorkOrder item) async =>
      HiveService.workOrderBox.put(item.id, item);

  @override
  Future<void> hapus(String id) async => HiveService.workOrderBox.delete(id);

  Future<bool> selesaikanTiket(WorkOrder wo) async {
    final partRepo = PartRepository();
    for (final item in wo.items) {
      final part = await partRepo.ambil(item.partId);
      if (part == null || part.stock < item.quantity) return false;
    }
    for (final item in wo.items) {
      final part = await partRepo.ambil(item.partId);
      if (part != null) {
        part.stock = part.stock - item.quantity;
        await partRepo.simpan(part);
      }
    }
    await simpan(wo.copyWith(status: WorkOrderStatus.completed));
    return true;
  }
}
