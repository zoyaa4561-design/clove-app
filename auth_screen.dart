import 'package:flutter/material.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';
import 'customer_shell.dart';
import 'admin_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  String _mode = 'login'; // 'login' | 'register' | 'forgot'
  bool _obscure = true;
  String? _error;

  final _idCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  final _regNameCtrl = TextEditingController();
  final _regUserCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPhoneCtrl = TextEditingController();
  final _regPassCtrl = TextEditingController();

  final _forgotEmailCtrl = TextEditingController();
  final _forgotPassCtrl = TextEditingController();

  Future<void> _handleLogin() async {
    final store = CloveStoreScope.of(context);
    final err = await store.login(_idCtrl.text, _passCtrl.text);
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    final isAdmin = store.currentUser?.role == 'admin';
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => isAdmin ? const AdminShell() : const CustomerShell(),
      ),
    );
  }

  void _handleRegister() {
    final store = CloveStoreScope.of(context);
    if (_regPassCtrl.text.length < 6) {
      setState(() => _error = 'Password minimal 6 karakter.');
      return;
    }
    final err = store.register(
      name: _regNameCtrl.text,
      username: _regUserCtrl.text,
      email: _regEmailCtrl.text,
      phone: _regPhoneCtrl.text,
      password: _regPassCtrl.text,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CustomerShell()),
    );
  }

  void _handleForgot() {
    final store = CloveStoreScope.of(context);
    final err = store.resetPassword(_forgotEmailCtrl.text, _forgotPassCtrl.text);
    if (err != null) {
      setState(() => _error = err);
    } else {
      setState(() {
        _error = null;
        _mode = 'login';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password berhasil diperbarui. Silakan login.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CloveColors.ivory,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.eco_rounded, size: 36, color: CloveColors.forestGreen),
                const SizedBox(height: 6),
                const Text(
                  'CLOVE.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: CloveColors.charcoal),
                ),
                const Text(
                  'Your Style, Your Story',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontStyle: FontStyle.italic, color: CloveColors.forestGreen),
                ),
                const SizedBox(height: 24),
                if (_error != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(_error!, style: TextStyle(color: Colors.red.shade800, fontSize: 12)),
                  ),
                if (_mode == 'login') ...[
                  TextField(
                    controller: _idCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Email atau Username',
                      hintText: 'Masukkan email atau username',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Masukkan kata sandi',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => setState(() {
                        _error = null;
                        _mode = 'forgot';
                      }),
                      child: const Text('Lupa Password?'),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _handleLogin,
                    child: const Text('Login'),
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: () => setState(() {
                      _error = null;
                      _mode = 'register';
                    }),
                    child: const Text('Belum punya akun? Daftar'),
                  ),
                ] else if (_mode == 'register') ...[
                  TextField(controller: _regNameCtrl, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
                  const SizedBox(height: 12),
                  TextField(controller: _regUserCtrl, decoration: const InputDecoration(labelText: 'Username')),
                  const SizedBox(height: 12),
                  TextField(controller: _regEmailCtrl, decoration: const InputDecoration(labelText: 'Email')),
                  const SizedBox(height: 12),
                  TextField(controller: _regPhoneCtrl, decoration: const InputDecoration(labelText: 'No. HP')),
                  const SizedBox(height: 12),
                  TextField(controller: _regPassCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
                  const SizedBox(height: 18),
                  ElevatedButton(onPressed: _handleRegister, child: const Text('Daftar Sekarang')),
                  TextButton(
                    onPressed: () => setState(() => _mode = 'login'),
                    child: const Text('Sudah punya akun? Login'),
                  ),
                ] else ...[
                  TextField(controller: _forgotEmailCtrl, decoration: const InputDecoration(labelText: 'Email Akun')),
                  const SizedBox(height: 12),
                  TextField(controller: _forgotPassCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password Baru')),
                  const SizedBox(height: 18),
                  ElevatedButton(onPressed: _handleForgot, child: const Text('Simpan Password Baru')),
                  TextButton(
                    onPressed: () => setState(() => _mode = 'login'),
                    child: const Text('Kembali ke Login'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
