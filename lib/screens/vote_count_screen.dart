import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:fl_chart/fl_chart.dart';

import '../data/bulukumba_data.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';
import 'vote_input_screen.dart';

class VoteCountScreen extends StatelessWidget {
  const VoteCountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Real Count Suara'),
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'Daftar TPS'), Tab(text: 'Rekap')],
          ),
        ),
        body: const TabBarView(children: [_TpsTab(), _RecapTab()]),
      ),
    );
  }
}

// ---------------- TPS ----------------

class _TpsTab extends StatelessWidget {
  const _TpsTab();

  @override
  Widget build(BuildContext context) {
    final tps = context.watch<TpsProvider>();
    final votes = context.watch<VoteCountProvider>();
    final volunteers = context.watch<VolunteerProvider>();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTps(context),
        child: const Icon(Icons.add_business_rounded),
      ),
      body: tps.items.isEmpty
          ? const EmptyState(
              icon: Icons.store_mall_directory_rounded,
              message: 'Belum ada TPS terdaftar.\nTambahkan TPS di dapil Anda untuk mulai memantau.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: tps.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final t = tps.items[i];
                final reported = votes.isTpsReported(t.id);
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: reported ? AppColors.teal.withOpacity(0.4) : AppColors.navy.withOpacity(0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('${t.namaTps} • ${t.desa}',
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                          PillBadge(
                            text: reported ? 'Sudah lapor' : 'Belum lapor',
                            color: reported ? AppColors.teal : const Color(0xFF9AA3AE),
                          ),
                        ],
                      ),
                      Text('${t.kecamatan} • ${t.dapil}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: t.saksiId.isEmpty ? null : t.saksiId,
                              decoration: const InputDecoration(
                                labelText: 'Saksi',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              items: volunteers.items
                                  .map((v) => DropdownMenuItem(value: v.id, child: Text(v.nama)))
                                  .toList(),
                              onChanged: (v) {
                                if (v == null) return;
                                final nama = volunteers.items.firstWhere((e) => e.id == v).nama;
                                context.read<TpsProvider>().assignSaksi(t.id, v, nama);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: reported ? AppColors.teal : AppColors.navy,
                            ),
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => VoteInputScreen(tps: t),
                              ));
                            },
                            child: Text(reported ? 'Lihat' : 'Input'),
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

  void _showAddTps(BuildContext context) {
    String kecamatan = BulukumbaData.kecamatanList.first;
    String desa = BulukumbaData.desaSeed[kecamatan]!.first;
    final namaTpsCtrl = TextEditingController(text: 'TPS 01');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final dapil = BulukumbaData.dapilOfKecamatan(kecamatan);
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Tambah TPS', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  TextField(controller: namaTpsCtrl, decoration: const InputDecoration(labelText: 'Nama TPS')),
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
                  Text('Dapil otomatis: $dapil', style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280))),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (namaTpsCtrl.text.trim().isEmpty) return;
                        context.read<TpsProvider>().add(TpsEntry(
                              id: const Uuid().v4(),
                              namaTps: namaTpsCtrl.text.trim(),
                              kecamatan: kecamatan,
                              desa: desa,
                              dapil: dapil,
                            ));
                        Navigator.pop(ctx);
                      },
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------- REKAP ----------------

class _RecapTab extends StatelessWidget {
  const _RecapTab();

  @override
  Widget build(BuildContext context) {
    final votes = context.watch<VoteCountProvider>();
    final tps = context.watch<TpsProvider>();
    final totals = votes.totalSuaraPartai();
    final sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(8).toList();
    final maxVal = top.isEmpty ? 1 : top.first.value.toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Suara Kandidat Kita (Sementara)',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5)),
              const SizedBox(height: 4),
              Text('${votes.totalSuaraKandidatKita}',
                  style: const TextStyle(
                      color: AppColors.gold, fontSize: 34, fontWeight: FontWeight.w900)),
              Text('dari ${votes.items.length} TPS yang sudah lapor (total ${tps.items.length} TPS terdaftar)',
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Perolehan Suara Partai (8 teratas)'),
        if (top.isEmpty)
          const EmptyState(icon: Icons.bar_chart_rounded, message: 'Belum ada data suara masuk.')
        else
          Container(
            height: 260,
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.navy.withOpacity(0.08)),
            ),
            child: BarChart(
              BarChartData(
                maxY: maxVal * 1.2,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= top.length) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(top[idx].key, style: const TextStyle(fontSize: 10)),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  for (int i = 0; i < top.length; i++)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(
                        toY: top[i].value.toDouble(),
                        color: i == 0 ? AppColors.gold : AppColors.teal,
                        width: 22,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ]),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Progres Lapor per Dapil'),
        ...BulukumbaData.dapilList.map((d) {
          final totalTps = tps.byDapil(d.nama).length;
          final reported = votes.reportedTpsCountInDapil(d.nama);
          final pct = totalTps == 0 ? 0.0 : reported / totalTps;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.navy.withOpacity(0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: pct.clamp(0, 1),
                    minHeight: 8,
                    backgroundColor: AppColors.navy.withOpacity(0.08),
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(height: 6),
                Text('$reported dari $totalTps TPS terdaftar sudah lapor',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              ],
            ),
          );
        }),
      ],
    );
  }
}
