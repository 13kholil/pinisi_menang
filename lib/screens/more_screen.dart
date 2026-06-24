import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../admin_provider.dart';
import '../theme.dart';
import 'materials_screen.dart';
import 'reports_screen.dart';
import 'admin/admin_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lainnya')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MenuCard(
            icon: Icons.admin_panel_settings_rounded,
            color: AppColors.navy,
            title: 'Admin',
            subtitle: 'Kelola kandidat, partai, dan pengaturan aplikasi',
            onTap: () => _promptPassword(context),
          ),
          const SizedBox(height: 12),
          _MenuCard(
            icon: Icons.campaign_rounded,
            color: AppColors.gold,
            title: 'Materi Kampanye',
            subtitle: 'Poster, video, dan program kerja untuk dibagikan relawan',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const MaterialsScreen())),
          ),
          const SizedBox(height: 12),
          _MenuCard(
            icon: Icons.edit_location_alt_rounded,
            color: AppColors.coral,
            title: 'Laporan Lapangan',
            subtitle: 'Catatan kegiatan relawan lengkap dengan foto & lokasi GPS',
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ReportsScreen())),
          ),
        ],
      ),
    );
  }

  void _promptPassword(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Password Admin'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Masukkan password',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final admin = context.read<AdminProvider>();
              if (admin.verifyPassword(ctrl.text.trim())) {
                Navigator.pop(ctx);
                Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const AdminScreen()));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password salah!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Masuk'),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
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
