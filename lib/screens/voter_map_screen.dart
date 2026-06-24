import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/bulukumba_data.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

/// Catatan desain: modul ini memetakan KEKUATAN SUARA per area (desa/kecamatan),
/// bukan data pribadi pemilih satu-per-satu (NIK/nama di DPT). Itu sengaja —
/// menyimpan data pribadi pemilih individual berisiko melanggar UU Pelindungan
/// Data Pribadi & aturan kerahasiaan DPT KPU. Untuk strategi pemenangan,
/// data agregat per desa (estimasi DPT, target suara, jumlah simpatisan)
/// sudah cukup dan jauh lebih aman secara hukum.
class VoterMapScreen extends StatelessWidget {
  const VoterMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final areas = context.watch<AreaTargetProvider>();

    final byKecamatan = <String, List<dynamic>>{};
    for (final k in BulukumbaData.kecamatanList) {
      byKecamatan[k] = areas.items.where((a) => a.kecamatan == k).toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pemetaan Wilayah & Target Suara')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddArea(context),
        child: const Icon(Icons.add_location_alt_rounded),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, color: AppColors.navy, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Data di sini bersifat agregat per desa (bukan data pribadi pemilih) demi keamanan hukum.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.ink.withOpacity(0.8)),
                  ),
                ),
              ],
            ),
          ),
          SectionHeader(
            title: 'Target suara total: ${areas.totalTargetSuara}',
            subtitle: 'dari estimasi ${areas.totalEstimasiDpt} pemilih di area terpetakan',
          ),
          ...byKecamatan.entries.map((entry) {
            final kecamatan = entry.key;
            final items = entry.value;
            final dapil = BulukumbaData.dapilOfKecamatan(kecamatan);
            final targetTotal = items.fold<int>(0, (a, b) => a + b.targetSuara as int);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.navy.withOpacity(0.08)),
              ),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                title: Text(kecamatan, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('$dapil • ${items.length} desa dipetakan • target $targetTotal suara',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                children: items.isEmpty
                    ? [const Padding(
                        padding: EdgeInsets.all(14),
                        child: Text('Belum ada desa dipetakan di kecamatan ini.',
                            style: TextStyle(color: Color(0xFF9AA3AE))),
                      )]
                    : items.map<Widget>((a) {
                        return ListTile(
                          title: Text(a.desa, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            'Estimasi DPT: ${a.estimasiDpt} • Simpatisan: ${a.jumlahSimpatisan}'
                            '${a.catatan.isNotEmpty ? '\n${a.catatan}' : ''}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          isThreeLine: a.catatan.isNotEmpty,
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${a.targetSuara}',
                                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                              const Text('target', style: TextStyle(fontSize: 10, color: Color(0xFF9AA3AE))),
                            ],
                          ),
                          onLongPress: () => context.read<AreaTargetProvider>().remove(a.id),
                        );
                      }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showAddArea(BuildContext context) {
    String kecamatan = BulukumbaData.kecamatanList.first;
    String desa = BulukumbaData.desaSeed[kecamatan]!.first;
    final dptCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final simpatisanCtrl = TextEditingController();
    final catatanCtrl = TextEditingController();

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
                const Text('Petakan Desa', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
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
                TextField(controller: dptCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Estimasi jumlah DPT di desa ini')),
                const SizedBox(height: 10),
                TextField(controller: targetCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Target suara kandidat kita')),
                const SizedBox(height: 10),
                TextField(controller: simpatisanCtrl, keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Jumlah simpatisan terdata')),
                const SizedBox(height: 10),
                TextField(controller: catatanCtrl, maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Catatan strategi (opsional)')),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<AreaTargetProvider>().upsert(
                            kecamatan: kecamatan,
                            desa: desa,
                            estimasiDpt: int.tryParse(dptCtrl.text) ?? 0,
                            targetSuara: int.tryParse(targetCtrl.text) ?? 0,
                            jumlahSimpatisan: int.tryParse(simpatisanCtrl.text) ?? 0,
                            catatan: catatanCtrl.text.trim(),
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
