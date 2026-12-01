import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/widgets/mochi_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mochi_stok/features/auth/login_page.dart';
import 'package:mochi_stok/core/alert_settings.dart';

// Tombol titik 3: muncul menu Profil & Pengaturan.
class ProfileMenuButton extends StatelessWidget {
  const ProfileMenuButton({super.key});

  static const _red = Color(0xFFE53935);

  Future<void> _logout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu akan kembali ke halaman login.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;

    // Kembali ke login dan hapus semua halaman sebelumnya.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Menu',
      color: Colors.white,
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (value) {
        if (value == 'keluar') {
          _logout(context);
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                value == 'profil' ? const ProfilePage() : const SettingsPage(),
          ),
        );
      },
      // Kotak ungu muda dengan ikon titik 3 ungu.
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: MochiTheme.expirySoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.more_vert, color: MochiTheme.expiry, size: 20),
      ),
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'profil',
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 20, color: MochiTheme.expiry),
              SizedBox(width: 10),
              Text('Profil'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'pengaturan',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 20, color: MochiTheme.expiry),
              SizedBox(width: 10),
              Text('Pengaturan'),
            ],
          ),
        ),
        PopupMenuDivider(),
        PopupMenuItem(
          value: 'keluar',
          child: Row(
            children: [
              Icon(Icons.logout, size: 20, color: _red),
              SizedBox(width: 10),
              Text('Keluar', style: TextStyle(color: _red)),
            ],
          ),
        ),
      ],
    );
  }
}
// ---------------------------------------------------------------- Profil

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const _nameKey = 'profile_name';
  static const _passKey = 'profile_password';

  String _name = 'Admin';
  String _password = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _name = prefs.getString(_nameKey) ?? 'Admin';
      _password = prefs.getString(_passKey) ?? '';
    });
  }

  Future<void> _editName() async {
    final controller = TextEditingController(text: _name);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit nama'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, result);
    if (mounted) setState(() => _name = result);
  }

  Future<void> _editPassword() async {
    final newPass = TextEditingController();
    final confirm = TextEditingController();
    String? error;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Ganti password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: newPass,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password baru'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: confirm,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Ulangi password',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (newPass.text.length < 6) {
                  setLocal(() => error = 'Minimal 6 karakter');
                } else if (newPass.text != confirm.text) {
                  setLocal(() => error = 'Password tidak sama');
                } else {
                  Navigator.pop(ctx, newPass.text);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_passKey, result);
    if (!mounted) return;
    setState(() => _password = result);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Password diperbarui')));
  }

  @override
  Widget build(BuildContext context) {
    final initial = _name.isEmpty ? '?' : _name[0].toUpperCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: MochiTheme.expirySoft,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: MochiTheme.expiry,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              _name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: MochiTheme.ink,
              ),
            ),
          ),
          const SizedBox(height: 20),
          MochiCard(
            child: Column(
              children: [
                _ProfileRow(
                  icon: Icons.person_outline,
                  label: 'Nama',
                  value: _name,
                  onEdit: _editName,
                ),
                const Divider(color: MochiTheme.border, height: 1),
                _ProfileRow(
                  icon: Icons.lock_outline,
                  label: 'Password',
                  value: '••••••••',
                  onEdit: _editPassword,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onEdit,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: MochiTheme.expiry, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: MochiTheme.muted, fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: MochiTheme.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('Edit'),
            style: TextButton.styleFrom(foregroundColor: MochiTheme.expiry),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Pengaturan

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListenableBuilder(
        listenable: AlertSettings.instance,
        builder: (context, _) {
          final s = AlertSettings.instance;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              MochiCard(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: MochiTheme.expiry,
                      title: const Text('Peringatan stok menipis'),
                      subtitle: const Text('Tampil di lonceng notifikasi'),
                      value: s.lowStock,
                      onChanged: s.setLowStock,
                    ),
                    const Divider(color: MochiTheme.border, height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: MochiTheme.expiry,
                      title: const Text('Peringatan kadaluarsa'),
                      subtitle: const Text('Tampil di lonceng notifikasi'),
                      value: s.expiry,
                      onChanged: s.setExpiry,
                    ),
                    const Divider(color: MochiTheme.border, height: 1),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.info_outline,
                        color: MochiTheme.expiry,
                      ),
                      title: Text('Versi aplikasi'),
                      trailing: Text('1.0.0'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
