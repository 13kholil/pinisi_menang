import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../models.dart';
import '../../admin_provider.dart';
import '../../data/bulukumba_data.dart';
import '../../theme.dart';
import '../../widgets/common_widgets.dart';

class AdminCandidatesScreen extends StatelessWidget {
  const AdminCandidatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Data Kandidat')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
      body: admin.candidates.isEmpty
          ? const EmptyState(
              icon: Icons.person_rounded,
              message: 'Belum ada kandidat.\nTambahkan kandidat untuk tim pemenangan.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: admin.candidates.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final c = admin.candidates[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: c.aktif
                          ? AppColors.navy.withOpacity(0.08)
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.navy.withOpacity(0.1),
                        child: c.fotoPath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(26),
                                child: Image.file(File(c.fotoPath!), fit: BoxFit.cover),
                              )
                            : Text('${c.nomorUrut}',
                                style: const TextStyle(
                                    color: AppColors.navy, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(c.nama,
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                                if (!c.aktif)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 6),
                                    child: PillBadge(text: 'Nonaktif', color: AppColors.coral),
                                  ),
                              ],
                            ),
                            Text('No. Urut ${c.nomorUrut} • ${c.dapil}',
                                style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280))),
                            Text(c.status,
                                style: const TextStyle(fontSize: 12, color: AppColors.teal)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: AppColors.navy),
                        onPressed: () => _showForm(context, candidate: c),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                        onPressed: () => context.read<AdminProvider>().deleteCandidate(c.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showForm(BuildContext context, {Candidate? candidate}) {
    final namaCtrl = TextEditingController(text: candidate?.nama ?? '');
    final visiCtrl = TextEditingController(text: candidate?.visiMisi ?? '');
    final nomorCtrl =
        TextEditingController(text: candidate != null ? '${candidate.nomorUrut}' : '');
    String dapil = candidate?.dapil ?? BulukumbaData.dapilList.first.nama;
    String status = candidate?.status ?? 'Calon Baru';
    String? fotoPath = candidate?.fotoPath;
    bool aktif = candidate?.aktif ?? true;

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
                Text(candidate == null ? 'Tambah Kandidat' : 'Edit Kandidat',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                    if (picked != null) setState(() => fotoPath = picked.path);
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.navy.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: fotoPath == null
                        ? const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_a_photo_rounded, color: AppColors.navy),
                                SizedBox(height: 6),
                                Text('Pilih foto kandidat', style: TextStyle(fontSize: 12.5)),
                              ],
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(File(fotoPath!), fit: BoxFit.cover),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(controller: namaCtrl,
                    decoration: const InputDecoration(labelText: 'Nama lengkap kandidat')),
                const SizedBox(height: 10),
                TextField(controller: nomorCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Nomor urut')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: dapil,
                  decoration: const InputDecoration(labelText: 'Daerah Pemilihan (Dapil)'),
                  items: BulukumbaData.dapilList
                      .map((d) => DropdownMenuItem(value: d.nama, child: Text(d.nama)))
                      .toList(),
                  onChanged: (v) => setState(() => dapil = v!),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    'Petahana', 'Penantang', 'Calon Baru'
                  ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setState(() => status = v!),
                ),
                const SizedBox(height: 10),
                TextField(controller: visiCtrl, maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Visi & Misi / Deskripsi (opsional)')),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Kandidat aktif'),
                  value: aktif,
                  onChanged: (v) => setState(() => aktif = v),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (namaCtrl.text.trim().isEmpty || nomorCtrl.text.trim().isEmpty) return;
                      final admin = context.read<AdminProvider>();
                      if (candidate == null) {
                        admin.addCandidate(
                          nama: namaCtrl.text.trim(),
                          fotoPath: fotoPath,
                          nomorUrut: int.tryParse(nomorCtrl.text) ?? 0,
                          dapil: dapil,
                          visiMisi: visiCtrl.text.trim(),
                          status: status,
                        );
                      } else {
                        admin.updateCandidate(Candidate(
                          id: candidate.id,
                          nama: namaCtrl.text.trim(),
                          fotoPath: fotoPath,
                          nomorUrut: int.tryParse(nomorCtrl.text) ?? 0,
                          dapil: dapil,
                          visiMisi: visiCtrl.text.trim(),
                          status: status,
                          aktif: aktif,
                        ));
                      }
                      Navigator.pop(ctx);
                    },
                    child: Text(candidate == null ? 'Simpan' : 'Perbarui'),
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
