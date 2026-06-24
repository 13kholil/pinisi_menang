import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';
import '../data/bulukumba_data.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final volunteers = context.watch<VolunteerProvider>();
    final areas = context.watch<AreaTargetProvider>();
    final tps = context.watch<TpsProvider>();
    final votes = context.watch<VoteCountProvider>();
    final reports = context.watch<ReportProvider>();

    final totalTps = tps.items.length;
    final reportedTps = votes.items.length;
    final progress = totalTps == 0 ? 0.0 : reportedTps / totalTps;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pinisi Menang'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text('Dapil DPRD Bulukumba',
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12)),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => Future.wait([
          volunteers.load(), areas.load(), tps.load(), votes.load(), reports.load(),
        ]),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            // Kartu progress real count - hal paling kritis di hari H
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navy, AppColors.teal],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.fact_check_rounded, color: AppColors.gold, size: 22),
                      const SizedBox(width: 8),
                      const Text('Progres Real Count',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0, 1),
                      minHeight: 10,
                      backgroundColor: Colors.white.withOpacity(0.18),
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$reportedTps dari $totalTps TPS sudah lapor (${(progress * 100).toStringAsFixed(0)}%)',
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Total suara kandidat kita sementara: ${votes.totalSuaraKandidatKita}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Ringkasan Tim'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                StatCard(
                  label: 'Relawan terdaftar',
                  value: '${volunteers.items.length}',
                  icon: Icons.groups_rounded,
                ),
                StatCard(
                  label: 'Desa/Kelurahan dipetakan',
                  value: '${areas.items.length}',
                  icon: Icons.map_rounded,
                  color: AppColors.teal,
                ),
                StatCard(
                  label: 'Target suara total',
                  value: '${areas.totalTargetSuara}',
                  icon: Icons.flag_rounded,
                  color: AppColors.gold,
                ),
                StatCard(
                  label: 'Laporan lapangan hari ini',
                  value: '${reports.todayCount}',
                  icon: Icons.assignment_turned_in_rounded,
                  color: AppColors.coral,
                ),
              ],
            ),
            const SizedBox(height: 22),
            const SectionHeader(
              title: 'Peta Dapil DPRD Bulukumba',
              subtitle: '5 dapil • 40 kursi • 10 kecamatan',
            ),
            ...BulukumbaData.dapilList.map((d) {
              final reported = votes.reportedTpsCountInDapil(d.nama);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.navy.withOpacity(0.08)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42, height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.navy.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(d.nama.split(' ').last,
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.kecamatan.join(' • '),
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text('${d.kursi} kursi • ±${d.estimasiTps} TPS',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                        ],
                      ),
                    ),
                    PillBadge(text: '$reported TPS lapor'),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
