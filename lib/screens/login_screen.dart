import 'package:material_ui/material_ui.dart';

import '../main_layout.dart';
import '../models/user.dart';
import '../services/session_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _sembunyikanPassword = true;
  bool _loading = false;
  String? _pesanError;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _pesanError = null;
    });
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    if (SessionService.cekLogin(
      _usernameController.text,
      _passwordController.text,
    )) {
      const Pengguna teknisi = Teknisi(
        id: 'u1',
        nama: 'Teknisi',
        username: SessionService.demoUsername,
      );
      await SessionService.simpanLogin(teknisi.username);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(teknisi.sapaan())));
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const MainLayout()));
    } else {
      setState(() {
        _loading = false;
        _pesanError = 'Username atau kata sandi salah.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/smartfix_logo.png',
                width: 96,
                height: 96,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.build_circle,
                  size: 96,
                  color: Color(0xFF14B8A6),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'SmartFix',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Inventaris & Perbaikan Smartphone',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordController,
                obscureText: _sembunyikanPassword,
                decoration: InputDecoration(
                  labelText: 'Kata Sandi',
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _sembunyikanPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(
                        () => _sembunyikanPassword = !_sembunyikanPassword,
                      );
                    },
                  ),
                ),
              ),
              if (_pesanError != null) ...[
                const SizedBox(height: 12),
                Text(_pesanError!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Masuk'),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Akun demo: teknisi / smartfix123',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
