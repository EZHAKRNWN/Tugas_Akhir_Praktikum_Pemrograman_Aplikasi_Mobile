import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _keyLoggedIn = 'is_logged_in';
  static const String _keyUsername = 'username';
  static const String _keyUserName = 'user_name';
  static const String _keyNotifEnabled = 'notif_enabled';

  static const String demoUsername = 'teknisi';
  static const String demoPassword = 'smartfix123';

  static bool cekLogin(String username, String password) {
    return username.trim() == demoUsername && password.trim() == demoPassword;
  }

  static Future<void> simpanLogin(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, true);
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyUserName, 'Teknisi');
  }

  static Future<bool> sudahLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  static Future<String?> namaPengguna() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  static Future<void> hapusLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoggedIn);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyUserName);
  }

  static Future<bool> notifikasiAktif() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyNotifEnabled) ?? true;
  }

  static Future<void> setNotifikasiAktif(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotifEnabled, value);
  }
}
