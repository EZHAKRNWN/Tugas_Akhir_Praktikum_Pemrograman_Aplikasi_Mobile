import 'package:material_ui/material_ui.dart';

import 'main_layout.dart';
import 'screens/login_screen.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';
import 'services/push_notification_service.dart';
import 'services/session_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveService.init();
  await NotificationService().init();
  await PushNotificationService.init();

  final sudahLogin = await SessionService.sudahLogin();
  runApp(SmartFixApp(sudahLogin: sudahLogin));
}

class SmartFixApp extends StatelessWidget {
  final bool sudahLogin;

  const SmartFixApp({super.key, this.sudahLogin = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartFix Praktikum',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
        canvasColor: const Color(0xFF1E1E1E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF14B8A6),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF262626),
          foregroundColor: Color(0xFFF5F5F5),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF262626),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            side: BorderSide(color: Color(0xFF383838)),
          ),
        ),
      ),
      home: sudahLogin ? const MainLayout() : const LoginScreen(),
    );
  }
}
