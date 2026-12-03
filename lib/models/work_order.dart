import 'package:hive/hive.dart';

import 'base_model.dart';

enum WorkOrderStatus { pending, inProgress, completed, cancelled }

extension WorkOrderStatusLabel on WorkOrderStatus {
  String get label {
    switch (this) {
      case WorkOrderStatus.pending:
        return 'Menunggu';
      case WorkOrderStatus.inProgress:
        return 'Dikerjakan';
      case WorkOrderStatus.completed:
        return 'Selesai';
      case WorkOrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }
}

class WorkOrderItem {
  final String partId;
  final String partName;
  final int quantity;
  final double priceAtOrder;

  const WorkOrderItem({
    required this.partId,
    required this.partName,
    required this.quantity,
    required this.priceAtOrder,
  });

  factory WorkOrderItem.fromJson(Map<String, dynamic> json) {
    return WorkOrderItem(
      partId: (json['part_id'] ?? json['partId'] ?? '').toString(),
      partName: (json['part_name'] ?? json['partName'] ?? '').toString(),
      quantity: (json['quantity'] ?? 0) is num
          ? ((json['quantity'] ?? 0) as num).toInt()
          : 0,
      priceAtOrder: (json['price'] ?? 0) is num
          ? ((json['price'] ?? 0) as num).toDouble()
          : 0,
    );
  }

  double get subtotal => quantity * priceAtOrder;

  Map<String, dynamic> toJson() => {
    'part_id': partId,
    'part_name': partName,
    'quantity': quantity,
    'price': priceAtOrder,
  };
}

class WorkOrder extends BaseModel {
  @override
  final String id;
  final String woNumber;
  final String customerName;
  final String customerPhone;
  final String deviceModel;
  final String deviceIssue;
  final double estimatedCost;
  final WorkOrderStatus status;
  final List<WorkOrderItem> items;
  final DateTime createdAt;

  const WorkOrder({
    required this.id,
    required this.woNumber,
    required this.customerName,
    this.customerPhone = '',
    required this.deviceModel,
    required this.deviceIssue,
    this.estimatedCost = 0,
    this.status = WorkOrderStatus.pending,
    this.items = const [],
    required this.createdAt,
  });

  factory WorkOrder.create({
    required String customerName,
    String customerPhone = '',
    required String deviceModel,
    required String deviceIssue,
    double estimatedCost = 0,
    List<WorkOrderItem> items = const [],
  }) {
    final now = DateTime.now();
    return WorkOrder(
      id: now.millisecondsSinceEpoch.toString(),
      woNumber: 'WO-SF-${now.year}-${now.millisecondsSinceEpoch % 100000}',
      customerName: customerName,
      customerPhone: customerPhone,
      deviceModel: deviceModel,
      deviceIssue: deviceIssue,
      estimatedCost: estimatedCost,
      status: WorkOrderStatus.pending,
      items: items,
      createdAt: now,
    );
  }

  factory WorkOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return WorkOrder(
      id: (json['id'] ?? '').toString(),
      woNumber: (json['wo_number'] ?? json['woNumber'] ?? '').toString(),
      customerName: (json['customer_name'] ?? json['customerName'] ?? '')
          .toString(),
      customerPhone: (json['customer_phone'] ?? json['customerPhone'] ?? '')
          .toString(),
      deviceModel: (json['device_model'] ?? json['deviceModel'] ?? '')
          .toString(),
      deviceIssue: (json['device_issue'] ?? json['deviceIssue'] ?? '')
          .toString(),
      estimatedCost:
          (json['estimated_cost'] ?? json['estimatedCost'] ?? 0) is num
          ? ((json['estimated_cost'] ?? json['estimatedCost'] ?? 0) as num)
                .toDouble()
          : 0,
      status:
          WorkOrderStatus.values[(json['status'] is num)
              ? (json['status'] as num).toInt()
              : 0],
      items: rawItems is List
          ? rawItems
                .map(
                  (e) => WorkOrderItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const [],
      createdAt: json['created_at'] is num
          ? DateTime.fromMillisecondsSinceEpoch(
              (json['created_at'] as num).toInt(),
            )
          : DateTime.now(),
    );
  }

  double get totalBiayaPart =>
      items.fold(0, (sum, item) => sum + item.subtotal);

  WorkOrder copyWith({WorkOrderStatus? status}) {
    return WorkOrder(
      id: id,
      woNumber: woNumber,
      customerName: customerName,
      customerPhone: customerPhone,
      deviceModel: deviceModel,
      deviceIssue: deviceIssue,
      estimatedCost: estimatedCost,
      status: status ?? this.status,
      items: items,
      createdAt: createdAt,
    );
  }

  @override
  String ringkasan() => '$woNumber • $deviceModel • ${status.label}';

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'wo_number': woNumber,
    'customer_name': customerName,
    'customer_phone': customerPhone,
    'device_model': deviceModel,
    'device_issue': deviceIssue,
    'estimated_cost': estimatedCost,
    'status': status.index,
    'items': items.map((e) => e.toJson()).toList(),
    'created_at': createdAt.millisecondsSinceEpoch,
  };
}

class WorkOrderItemAdapter extends TypeAdapter<WorkOrderItem> {
  @override
  final int typeId = 1;

  @override
  WorkOrderItem read(BinaryReader reader) {
    return WorkOrderItem(
      partId: reader.readString(),
      partName: reader.readString(),
      quantity: reader.readInt(),
      priceAtOrder: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, WorkOrderItem obj) {
    writer.writeString(obj.partId);
    writer.writeString(obj.partName);
    writer.writeInt(obj.quantity);
    writer.writeDouble(obj.priceAtOrder);
  }
}

class WorkOrderAdapter extends TypeAdapter<WorkOrder> {
  @override
  final int typeId = 2;

  @override
  WorkOrder read(BinaryReader reader) {
    final itemsLength = reader.readInt();
    final items = <WorkOrderItem>[];
    for (var i = 0; i < itemsLength; i++) {
      items.add(reader.read() as WorkOrderItem);
    }
    return WorkOrder(
      id: reader.readString(),
      woNumber: reader.readString(),
      customerName: reader.readString(),
      customerPhone: reader.readString(),
      deviceModel: reader.readString(),
      deviceIssue: reader.readString(),
      estimatedCost: reader.readDouble(),
      status: WorkOrderStatus.values[reader.readInt()],
      items: items,
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, WorkOrder obj) {
    writer.writeInt(obj.items.length);
    for (final item in obj.items) {
      writer.write(item);
    }
    writer.writeString(obj.id);
    writer.writeString(obj.woNumber);
    writer.writeString(obj.customerName);
    writer.writeString(obj.customerPhone);
    writer.writeString(obj.deviceModel);
    writer.writeString(obj.deviceIssue);
    writer.writeDouble(obj.estimatedCost);
    writer.writeInt(obj.status.index);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}
