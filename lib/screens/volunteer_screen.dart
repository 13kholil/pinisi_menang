import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../data/bulukumba_data.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class VolunteerScreen extends StatelessWidget {
  const VolunteerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tim Pemenangan'),
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Relawan'),
              Tab(text: 'Tugas & Koordinasi'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_VolunteerTab(), _TaskTab()],
        ),
      ),
    );
  }
}

// ---------------- RELAWAN ----------------

class _VolunteerTab extends StatelessWidget {
  const _VolunteerTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VolunteerProvider>();
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddVolunteer(context),
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
      body: provider.items.isEmpty
          ? const EmptyState(
              icon: Icons.groups_rounded,
              message: 'Belum ada relawan terdaftar.\nTekan tombol + untuk menambah.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: provider.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final v = provider.items[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.navy.withOpacity(0.08)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.navy.withOpacity(0.1),
                        child: Text(v.nama.isNotEmpty ? v.nama[0].toUpperCase() : '?',
                            style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(v.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text('${v.desa}, ${v.kecamatan}',
                                style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280))),
                            Text(v.noHp, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                          ],
                        ),
                      ),
                      PillBadge(text: v.peran),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                        onPressed: () => provider.remove(v.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showAddVolunteer(BuildContext context) {
    final namaCtrl = TextEditingController();
    final hpCtrl = TextEditingController();
    String kecamatan = BulukumbaData.kecamatanList.first;
    String desa = BulukumbaData.desaSeed[kecamatan]!.first;
    String peran = 'Relawan';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Tambah Relawan', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama lengkap')),
                const SizedBox(height: 10),
                TextField(controller: hpCtrl, keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'No. HP / WhatsApp')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: kecamatan,
                  decoration: const InputDecoration(labelText: 'Kecamatan'),
                  items: BulukumbaData.kecamatanList
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) => setState(() {
                    kecamatan = v!;
                    desa = BulukumbaData.desaSeed[kecamatan]!.first;
                  }),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: desa,
                  decoration: const InputDecoration(labelText: 'Desa/Kelurahan'),
                  items: (BulukumbaData.desaSeed[kecamatan] ?? [])
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setState(() => desa = v!),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: peran,
                  decoration: const InputDecoration(labelText: 'Peran'),
                  items: const [
                    'Koordinator Kecamatan', 'Koordinator Desa', 'Relawan', 'Saksi TPS'
                  ].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: (v) => setState(() => peran = v!),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (namaCtrl.text.trim().isEmpty) return;
                      context.read<VolunteerProvider>().add(
                            nama: namaCtrl.text.trim(),
                            noHp: hpCtrl.text.trim(),
                            kecamatan: kecamatan,
                            desa: desa,
                            peran: peran,
                          );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- TUGAS ----------------

class _TaskTab extends StatelessWidget {
  const _TaskTab();

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>();
    final df = DateFormat('d MMM yyyy', 'id_ID');
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTask(context),
        child: const Icon(Icons.add_task_rounded),
      ),
      body: tasks.items.isEmpty
          ? const EmptyState(
              icon: Icons.checklist_rounded,
              message: 'Belum ada tugas.\nBuat tugas untuk koordinasi relawan & saksi.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: tasks.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final t = tasks.items[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.navy.withOpacity(0.08)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: t.selesai,
                        activeColor: AppColors.teal,
                        onChanged: (_) => tasks.toggleDone(t.id),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.judul,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  decoration: t.selesai ? TextDecoration.lineThrough : null,
                                  color: t.selesai ? const Color(0xFF9AA3AE) : AppColors.ink,
                                )),
                            if (t.deskripsi.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(t.deskripsi, style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280))),
                              ),
                            const SizedBox(height: 6),
                            Wrap(spacing: 6, runSpacing: 6, children: [
                              PillBadge(text: t.penanggungJawabNama, color: AppColors.navy),
                              PillBadge(text: df.format(t.tanggal), color: AppColors.gold),
                            ]),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                        onPressed: () => tasks.remove(t.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showAddTask(BuildContext context) {
    final judulCtrl = TextEditingController();
    final desCtrl = TextEditingController();
    final volunteers = context.read<VolunteerProvider>().items;
    if (volunteers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan relawan dulu sebelum membuat tugas.')),
      );
      return;
    }
    String pjId = volunteers.first.id;
    String pjNama = volunteers.first.nama;
    DateTime tanggal = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Tambah Tugas', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                TextField(controller: judulCtrl, decoration: const InputDecoration(labelText: 'Judul tugas')),
                const SizedBox(height: 10),
                TextField(controller: desCtrl, maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Detail (opsional)')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: pjId,
                  decoration: const InputDecoration(labelText: 'Penanggung jawab'),
                  items: volunteers
                      .map((v) => DropdownMenuItem(value: v.id, child: Text(v.nama)))
                      .toList(),
                  onChanged: (v) => setState(() {
                    pjId = v!;
                    pjNama = volunteers.firstWhere((e) => e.id == v).nama;
                  }),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Tanggal: ${DateFormat('d MMM yyyy', 'id_ID').format(tanggal)}'),
                  trailing: const Icon(Icons.calendar_month_rounded, color: AppColors.navy),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: tanggal,
                      firstDate: DateTime.now().subtract(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setState(() => tanggal = picked);
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (judulCtrl.text.trim().isEmpty) return;
                      context.read<TaskProvider>().add(
                            judul: judulCtrl.text.trim(),
                            deskripsi: desCtrl.text.trim(),
                            penanggungJawabId: pjId,
                            penanggungJawabNama: pjNama,
                            tanggal: tanggal,
                          );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Simpan Tugas'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
