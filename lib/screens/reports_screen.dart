import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';

import '../data/bulukumba_data.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reports = context.watch<ReportProvider>();
    final df = DateFormat('d MMM yyyy, HH:mm', 'id_ID');

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Lapangan')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddReport(context),
        child: const Icon(Icons.add_location_alt_rounded),
      ),
      body: reports.items.isEmpty
          ? const EmptyState(
              icon: Icons.assignment_rounded,
              message: 'Belum ada laporan kegiatan.\nRelawan bisa lapor sosialisasi, bagi materi, dll.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: reports.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final r = reports.items[i];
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
                      if (r.fotoPath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(File(r.fotoPath!), width: 64, height: 64, fit: BoxFit.cover),
                        )
                      else
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.navy.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.image_not_supported_rounded, color: Color(0xFF9AA3AE)),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.kegiatan, style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text('${r.relawanNama} • ${r.desa}, ${r.kecamatan}',
                                style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280))),
                            if (r.catatan.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(r.catatan, style: const TextStyle(fontSize: 12.5)),
                              ),
                            const SizedBox(height: 6),
                            Wrap(spacing: 6, runSpacing: 6, children: [
                              PillBadge(text: df.format(r.waktu), color: AppColors.navy),
                              if (r.lat != null)
                                PillBadge(text: 'GPS tercatat', color: AppColors.teal),
                            ]),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                        onPressed: () => reports.remove(r.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showAddReport(BuildContext context) {
    final volunteers = context.read<VolunteerProvider>().items;
    if (volunteers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan relawan dulu di menu Tim sebelum membuat laporan.')),
      );
      return;
    }
    String relawanId = volunteers.first.id;
    String relawanNama = volunteers.first.nama;
    String kecamatan = volunteers.first.kecamatan;
    String desa = volunteers.first.desa;
    final kegiatanCtrl = TextEditingController();
    final catatanCtrl = TextEditingController();
    String? fotoPath;
    double? lat;
    double? lng;
    bool fetchingLoc = false;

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
                const Text('Lapor Kegiatan', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
                    if (picked != null) setState(() => fotoPath = picked.path);
                  },
                  child: Container(
                    height: 130,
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
                                Icon(Icons.camera_alt_rounded, color: AppColors.navy),
                                SizedBox(height: 6),
                                Text('Foto bukti kegiatan', style: TextStyle(fontSize: 12.5)),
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
                DropdownButtonFormField<String>(
                  initialValue: relawanId,
                  decoration: const InputDecoration(labelText: 'Relawan'),
                  items: volunteers.map((v) => DropdownMenuItem(value: v.id, child: Text(v.nama))).toList(),
                  onChanged: (v) {
                    final vol = volunteers.firstWhere((e) => e.id == v);
                    setState(() {
                      relawanId = vol.id;
                      relawanNama = vol.nama;
                      kecamatan = vol.kecamatan;
                      desa = vol.desa;
                    });
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: kecamatan,
                  decoration: const InputDecoration(labelText: 'Kecamatan lokasi kegiatan'),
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
                TextField(controller: kegiatanCtrl,
                    decoration: const InputDecoration(labelText: 'Jenis kegiatan (contoh: Sosialisasi door-to-door)')),
                const SizedBox(height: 10),
                TextField(controller: catatanCtrl, maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Catatan tambahan (opsional)')),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    setState(() => fetchingLoc = true);
                    try {
                      final perm = await Geolocator.checkPermission();
                      if (perm == LocationPermission.denied) {
                        await Geolocator.requestPermission();
                      }
                      final pos = await Geolocator.getCurrentPosition();
                      setState(() {
                        lat = pos.latitude;
                        lng = pos.longitude;
                      });
                    } catch (_) {
                      // lokasi tidak tersedia (misal izin ditolak / dijalankan di emulator tanpa GPS)
                    } finally {
                      setState(() => fetchingLoc = false);
                    }
                  },
                  icon: const Icon(Icons.my_location_rounded),
                  label: Text(lat == null
                      ? (fetchingLoc ? 'Mengambil lokasi...' : 'Tandai lokasi GPS sekarang')
                      : 'Lokasi tercatat ✓'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (kegiatanCtrl.text.trim().isEmpty) return;
                      context.read<ReportProvider>().add(FieldReport(
                            id: const Uuid().v4(),
                            relawanId: relawanId,
                            relawanNama: relawanNama,
                            kecamatan: kecamatan,
                            desa: desa,
                            kegiatan: kegiatanCtrl.text.trim(),
                            catatan: catatanCtrl.text.trim(),
                            fotoPath: fotoPath,
                            lat: lat,
                            lng: lng,
                            waktu: DateTime.now(),
                          ));
                      Navigator.pop(ctx);
                    },
                    child: const Text('Simpan Laporan'),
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
