import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';
import '../services/push_notification_service.dart';
import '../services/session_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifAktif = true;
  int _totalPart = 0;
  int _tiketSelesai = 0;
  int _tiketTertunda = 0;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final notif = await SessionService.notifikasiAktif();
    final parts = await PartRepository().ambilSemua();
    final tiket = await WorkOrderRepository().ambilSemua();
    if (!mounted) return;
    setState(() {
      _notifAktif = notif;
      _totalPart = parts.length;
      _tiketSelesai = tiket.where((t) => t.status.name == 'completed').length;
      _tiketTertunda = tiket.where((t) => t.status.name != 'completed').length;
    });
  }

  Future<void> _logout() async {
    await SessionService.hapusLogin();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _stat(String nilai, String label) {
    return Column(
      children: [
        Text(
          nilai,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Pengguna teknisi = Teknisi(
      id: 'u1',
      nama: 'Teknisi',
      username: SessionService.demoUsername,
    );
    final token = PushNotificationService.token;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 48)),
            const SizedBox(height: 12),
            Text(
              teknisi.nama,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(teknisi.sapaan(), style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _stat('$_totalPart', 'Part'),
                _stat('$_tiketSelesai', 'Tiket Selesai'),
                _stat('$_tiketTertunda', 'Tiket Tertunda'),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Notifikasi Lokal'),
              subtitle: const Text(
                'Stok menipis, tiket selesai & pengingat tiket menunggu',
              ),
              value: _notifAktif,
              onChanged: (value) async {
                await SessionService.setNotifikasiAktif(value);
                final notificationService = NotificationService();
                final tiket = await WorkOrderRepository().ambilSemua();
                for (final workOrder in tiket) {
                  if (value) {
                    await notificationService.jadwalkanPengingatTiket(
                      workOrder,
                    );
                  } else {
                    await notificationService.batalkanPengingatTiket(workOrder);
                  }
                }
                if (!mounted) return;
                setState(() => _notifAktif = value);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active),
              title: const Text('Push Notification (FCM)'),
              subtitle: Text(
                PushNotificationService.terkonfigurasi
                    ? 'Terkonfigurasi. Token: ${token != null && token.length > 12 ? '${token.substring(0, 12)}...' : '-'}'
                    : 'Belum dikonfigurasi — ganti android/app/google-services.json dengan file asli Firebase (lihat README).',
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Keluar dari Sesi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
