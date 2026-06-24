import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../models.dart';
import '../../admin_provider.dart';
import '../../data/bulukumba_data.dart';
import '../../theme.dart';

final _warnaOptions = [
  '#0288D1', '#D32F2F', '#1976D2', '#388E3C', '#F57C00',
  '#7B1FA2', '#0097A7', '#C2185B', '#512DA8', '#00796B',
  '#E64A19', '#303F9F', '#5D4037', '#689F38', '#AFB42B',
];

class AdminPartiesScreen extends StatelessWidget {
  const AdminPartiesScreen({super.key});

  Color _parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final defaultParties = BulukumbaData.partaiList;

    return Scaffold(
      appBar: AppBar(title: const Text('Data Partai')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: AppColors.navy.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.navy, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Partai default sudah disediakan. Edit atau tambah partai baru sesuai kebutuhan.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.ink.withOpacity(0.8)),
                  ),
                ),
              ],
            ),
          ),
          if (admin.parties.isEmpty && defaultParties.isNotEmpty)
            ...defaultParties.map((nama) => _partyItem(context, null, nama)),
          ...admin.parties.map((p) => _partyItem(context, p, p.nama)),
        ],
      ),
    );
  }

  Widget _partyItem(BuildContext context, Party? party, String nama) {
    final admin = context.read<AdminProvider>();
    final color = party != null ? _parseColor(party.warna) : const Color(0xFF9AA3AE);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: party?.aktif ?? true
              ? color.withOpacity(0.3)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: party?.logoPath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(File(party!.logoPath!), fit: BoxFit.cover),
                  )
                : Center(
                    child: Text('${party?.nomorUrut ?? '-'}',
                        style: TextStyle(fontWeight: FontWeight.w800, color: color)),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (party != null && party.ketuaDaerah.isNotEmpty)
                  Text(party.ketuaDaerah,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              ],
            ),
          ),
          if (party != null) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.navy),
              onPressed: () => _showForm(context, party: party),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
              onPressed: () => admin.deleteParty(party.id),
            ),
          ] else
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: AppColors.teal),
              onPressed: () {
                admin.addParty(
                  nama: nama,
                  nomorUrut: BulukumbaData.partaiList.indexOf(nama) + 1,
                  warna: _warnaOptions[BulukumbaData.partaiList.indexOf(nama) % _warnaOptions.length],
                );
              },
            ),
        ],
      ),
    );
  }

  void _showForm(BuildContext context, {Party? party}) {
    final namaCtrl = TextEditingController(text: party?.nama ?? '');
    final ketuaCtrl = TextEditingController(text: party?.ketuaDaerah ?? '');
    final nomorCtrl = TextEditingController(text: party != null ? '${party.nomorUrut}' : '');
    String warna = party?.warna ?? _warnaOptions.first;
    String? logoPath = party?.logoPath;
    bool aktif = party?.aktif ?? true;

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
                Text(party == null ? 'Tambah Partai' : 'Edit Partai',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                    if (picked != null) setState(() => logoPath = picked.path);
                  },
                  child: Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.navy.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: logoPath == null
                        ? const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_a_photo_rounded, color: AppColors.navy),
                                SizedBox(height: 4),
                                Text('Pilih logo partai', style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(File(logoPath!), fit: BoxFit.contain),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(controller: namaCtrl,
                    decoration: const InputDecoration(labelText: 'Nama partai')),
                const SizedBox(height: 10),
                TextField(controller: nomorCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Nomor urut partai')),
                const SizedBox(height: 10),
                TextField(controller: ketuaCtrl,
                    decoration: const InputDecoration(labelText: 'Ketua partai daerah (opsional)')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: warna,
                  decoration: const InputDecoration(labelText: 'Warna partai'),
                  items: _warnaOptions.map((w) {
                    final c = Color(int.parse(w.replaceAll('#', 'FF'), radix: 16));
                    return DropdownMenuItem(
                      value: w,
                      child: Row(
                        children: [
                          Container(width: 20, height: 20, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4))),
                          const SizedBox(width: 8),
                          Text(w),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => warna = v!),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Partai aktif'),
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
                      if (party == null) {
                        admin.addParty(
                          nama: namaCtrl.text.trim(),
                          logoPath: logoPath,
                          warna: warna,
                          nomorUrut: int.tryParse(nomorCtrl.text) ?? 0,
                          ketuaDaerah: ketuaCtrl.text.trim(),
                        );
                      } else {
                        admin.updateParty(Party(
                          id: party.id,
                          nama: namaCtrl.text.trim(),
                          logoPath: logoPath,
                          warna: warna,
                          nomorUrut: int.tryParse(nomorCtrl.text) ?? 0,
                          ketuaDaerah: ketuaCtrl.text.trim(),
                          aktif: aktif,
                        ));
                      }
                      Navigator.pop(ctx);
                    },
                    child: Text(party == null ? 'Simpan' : 'Perbarui'),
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
