import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../models/part.dart';
import '../models/work_order.dart';
import 'session_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  static const Duration _pengingatTiketDelay = Duration(hours: 1);
  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        'smartfix_praktikum_channel',
        'SmartFix Praktikum',
        channelDescription: 'Peringatan stok dan status perbaikan',
        importance: Importance.max,
        priority: Priority.high,
      );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _sudahInit = false;

  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> init() async {
    if (_sudahInit) return;
    timezone_data.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(
      android: android,
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings: settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _sudahInit = true;
  }

  Future<void> tampilkan({
    required int id,
    required String judul,
    required String isi,
  }) async {
    if (!await SessionService.notifikasiAktif()) return;
    const details = NotificationDetails(android: _androidDetails);
    await _plugin.show(
      id: id,
      title: judul,
      body: isi,
      notificationDetails: details,
    );
  }

  Future<void> peringatanStokMenipis(Part part) {
    return tampilkan(
      id: 101,
      judul: 'Stok Menipis: ${part.name}',
      isi: 'Sisa ${part.stock} pcs. Segera lakukan pengadaan.',
    );
  }

  Future<void> tiketSelesai(WorkOrder wo) {
    return tampilkan(
      id: 102,
      judul: 'Tiket ${wo.woNumber} Selesai',
      isi:
          '${wo.deviceModel} milik ${wo.customerName} sudah selesai diperbaiki.',
    );
  }

  Future<void> jadwalkanPengingatTiket(WorkOrder wo) async {
    if (wo.status != WorkOrderStatus.pending ||
        !await SessionService.notifikasiAktif()) {
      return;
    }

    final waktuPengingat = wo.createdAt.add(_pengingatTiketDelay);
    if (!waktuPengingat.isAfter(DateTime.now())) return;

    await _plugin.zonedSchedule(
      id: _idPengingatTiket(wo.id),
      title: 'Pengingat Tiket: ${wo.woNumber}',
      body: 'Tiket ${wo.deviceModel} masih menunggu. Segera mulai penanganan.',
      scheduledDate: timezone.TZDateTime.from(
        waktuPengingat,
        timezone.getLocation('UTC'),
      ),
      notificationDetails: const NotificationDetails(
        android: _androidDetails,
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> batalkanPengingatTiket(WorkOrder wo) {
    return _plugin.cancel(id: _idPengingatTiket(wo.id));
  }

  static int _idPengingatTiket(String workOrderId) {
    var hash = 0x811c9dc5;
    for (final codeUnit in workOrderId.codeUnits) {
      hash = ((hash ^ codeUnit) * 0x01000193) & 0xffffffff;
    }
    return 1000000 + (hash & 0x3fffffff);
  }
}
