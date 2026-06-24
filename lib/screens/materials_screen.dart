import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

import '../providers.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class MaterialsScreen extends StatelessWidget {
  const MaterialsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final materials = context.watch<MaterialProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Materi Kampanye')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMaterial(context),
        child: const Icon(Icons.add_photo_alternate_rounded),
      ),
      body: materials.items.isEmpty
          ? const EmptyState(
              icon: Icons.campaign_rounded,
              message: 'Belum ada materi kampanye.\nUnggah poster, foto, atau ringkasan program kerja.')
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: materials.items.length,
              itemBuilder: (context, i) {
                final m = materials.items[i];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.navy.withOpacity(0.08)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 1.3,
                        child: m.fotoPath != null
                            ? Image.file(File(m.fotoPath!), fit: BoxFit.cover, width: double.infinity)
                            : Container(
                                color: AppColors.navy.withOpacity(0.06),
                                child: const Icon(Icons.image_rounded, color: Color(0xFF9AA3AE), size: 36),
                              ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                        child: PillBadge(text: m.kategori),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                        child: Text(m.judul,
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton.icon(
                              onPressed: () => Share.share(
                                  '${m.judul}\n\n${m.deskripsi}\n\n#PinisiMenang #DPRDBulukumba'),
                              icon: const Icon(Icons.share_rounded, size: 16),
                              label: const Text('Bagikan', style: TextStyle(fontSize: 12)),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral, size: 18),
                            onPressed: () => materials.remove(m.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showAddMaterial(BuildContext context) {
    final judulCtrl = TextEditingController();
    final desCtrl = TextEditingController();
    String kategori = 'Poster';
    String? fotoPath;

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
                const Text('Tambah Materi Kampanye', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                    if (picked != null) setState(() => fotoPath = picked.path);
                  },
                  child: Container(
                    height: 140,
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
                                Text('Pilih foto/poster', style: TextStyle(fontSize: 12.5)),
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
                TextField(controller: judulCtrl, decoration: const InputDecoration(labelText: 'Judul materi')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: kategori,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: const ['Poster', 'Video', 'Program Kerja', 'Lainnya']
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) => setState(() => kategori = v!),
                ),
                const SizedBox(height: 10),
                TextField(controller: desCtrl, maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Keterangan / caption untuk dibagikan')),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (judulCtrl.text.trim().isEmpty) return;
                      context.read<MaterialProvider>().add(
                            judul: judulCtrl.text.trim(),
                            kategori: kategori,
                            deskripsi: desCtrl.text.trim(),
                            fotoPath: fotoPath,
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
