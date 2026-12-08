import 'package:flutter/material.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';
import 'about_screen.dart';
import 'addresses_screen.dart';
import 'auth_screen.dart';
import 'chat_screen.dart';
import 'orders_screen.dart';
import 'splash_screen.dart';
import 'wishlist_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _openEditProfile(BuildContext context, CloveStore store) {
    final nameCtrl = TextEditingController(text: store.currentUser?.name ?? '');
    final phoneCtrl = TextEditingController(text: store.currentUser?.phone ?? '');
    final emailCtrl = TextEditingController(text: store.currentUser?.email ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
            const SizedBox(height: 8),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'No. HP')),
            const SizedBox(height: 8),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              store.updateProfile(name: nameCtrl.text, phone: phoneCtrl.text, email: emailCtrl.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profil diperbarui.')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _openChangePassword(BuildContext context, CloveStore store) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ubah Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: oldCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password Lama')),
            const SizedBox(height: 8),
            TextField(controller: newCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password Baru')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final err = store.updateProfile(currentPassword: oldCtrl.text, newPassword: newCtrl.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(err ?? 'Password berhasil diubah.')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final user = store.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: CloveColors.cardCream,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: CloveColors.forestGreen,
                foregroundColor: Color(0xFFFAF9F6),
                child: Icon(Icons.person),
              ),
              title: Text(user?.name ?? 'Pelanggan', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${user?.email ?? ''}\n${user?.phone ?? ''}'),
              trailing: TextButton(
                onPressed: () => _openEditProfile(context, store),
                child: const Text('Edit'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: const Text('Pesanan Saya'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text('Wishlist'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline),
            title: const Text('Chat Admin CLOVE'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Daftar Alamat'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressesScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.key_outlined),
            title: const Text('Ubah Password'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openChangePassword(context, store),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Tentang CLOVE'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.slideshow_outlined),
            title: const Text('Putar Splash & Intro'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SplashScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Keluar Akun', style: TextStyle(color: Colors.red)),
            onTap: () {
              store.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
