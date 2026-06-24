import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../admin_provider.dart';
import '../../theme.dart';
import 'admin_candidates_screen.dart';
import 'admin_parties_screen.dart';
import 'admin_settings_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Card(
            icon: Icons.person_rounded,
            color: AppColors.navy,
            title: 'Data Kandidat',
            subtitle: 'Kelola nama, nomor urut, dapil, dan visi-misi kandidat',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AdminCandidatesScreen())),
          ),
          const SizedBox(height: 12),
          _Card(
            icon: Icons.flag_rounded,
            color: AppColors.teal,
            title: 'Data Partai',
            subtitle: 'Kelola nama partai, nomor urut, warna, dan logo',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AdminPartiesScreen())),
          ),
          const SizedBox(height: 12),
          _Card(
            icon: Icons.settings_rounded,
            color: AppColors.gold,
            title: 'Pengaturan Aplikasi',
            subtitle: 'Nama tim, target suara, tahun pemilu, dan lainnya',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AdminSettingsScreen())),
          ),
          const SizedBox(height: 12),
          _Card(
            icon: Icons.lock_rounded,
            color: Colors.deepPurple,
            title: 'Ganti Password Admin',
            subtitle: 'Ubah password untuk masuk ke menu admin',
            onTap: () => _changePassword(context),
          ),
          const SizedBox(height: 12),
          _Card(
            icon: Icons.delete_sweep_rounded,
            color: AppColors.coral,
            title: 'Reset Data',
            subtitle: 'Hapus semua data aplikasi (tidak bisa undo)',
            onTap: () => _confirmReset(context),
          ),
        ],
      ),
    );
  }

  void _changePassword(BuildContext context) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password Lama',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password Baru',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi Password Baru',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (newCtrl.text.trim() != confirmCtrl.text.trim()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password baru tidak cocok!'), behavior: SnackBarBehavior.floating),
                );
                return;
              }
              if (newCtrl.text.trim().length < 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password minimal 4 karakter!'), behavior: SnackBarBehavior.floating),
                );
                return;
              }
              try {
                await context.read<AdminProvider>().changePassword(
                  oldCtrl.text.trim(),
                  newCtrl.text.trim(),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password berhasil diubah!'), behavior: SnackBarBehavior.floating),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString()), behavior: SnackBarBehavior.floating),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Semua Data?'),
        content: const Text(
          'Semua data relawan, TPS, suara, laporan, kandidat, dan partai akan dihapus permanent. Password admin tetap aman. Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: () {
              context.read<AdminProvider>().resetAll();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Semua data telah direset')),
              );
            },
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _Card({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.navy.withOpacity(0.08)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                    const SizedBox(height: 3),
                    Text(subtitle, style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280))),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3AE)),
            ],
          ),
        ),
      ),
    );
  }
}
