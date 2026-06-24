import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../admin_provider.dart';
import '../../data/bulukumba_data.dart';
import '../../data/dpt_data.dart';
import '../../theme.dart';
import '../../widgets/common_widgets.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _teamNameCtrl = TextEditingController();
  final _candidateCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _regionCtrl = TextEditingController();
  final _provinceCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _electionTypeCtrl = TextEditingController();

  @override
  void dispose() {
    _teamNameCtrl.dispose();
    _candidateCtrl.dispose();
    _targetCtrl.dispose();
    _regionCtrl.dispose();
    _provinceCtrl.dispose();
    _yearCtrl.dispose();
    _electionTypeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    // Init controllers from settings (once)
    _teamNameCtrl.text = admin.getSetting('team_name', 'Tim Pemenangan');
    _candidateCtrl.text = admin.getSetting('main_candidate', '');
    _targetCtrl.text = admin.getSetting('target_vote', '0');
    _regionCtrl.text = admin.getSetting('region', 'Kabupaten Bulukumba');
    _provinceCtrl.text = admin.getSetting('province', 'Sulawesi Selatan');
    _yearCtrl.text = admin.getSetting('election_year', '2029');
    _electionTypeCtrl.text = admin.getSetting('election_type', 'Pileg DPRD Kabupaten');

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Aplikasi')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _saveAll(admin),
              icon: const Icon(Icons.save_rounded),
              label: const Text('Simpan Pengaturan'),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Identitas Tim'),
          const SizedBox(height: 10),
          _buildField('Nama Tim Pemenangan', Icons.badge_rounded, _teamNameCtrl),
          const SizedBox(height: 10),
          _buildField('Nama Kandidat Utama', Icons.person_rounded, _candidateCtrl),
          const SizedBox(height: 10),
          _buildField('Target Suara Keseluruhan', Icons.flag_rounded, _targetCtrl,
              keyboardType: TextInputType.number),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Wilayah & Pemilu'),
          const SizedBox(height: 10),
          _buildField('Kabupaten / Kota', Icons.map_rounded, _regionCtrl),
          const SizedBox(height: 10),
          _buildField('Provinsi', Icons.map_rounded, _provinceCtrl),
          const SizedBox(height: 10),
          _buildField('Tahun Pemilu', Icons.calendar_today_rounded, _yearCtrl,
              keyboardType: TextInputType.number),
          const SizedBox(height: 10),
          _buildField('Jenis Pemilu', Icons.how_to_vote_rounded, _electionTypeCtrl),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Callunk'),
          const SizedBox(height: 10),
          _infoBox(
            children: [
              _infoRow('Website', 'callunk.web.id'),
              _infoRow('Instagram', '@callunk_'),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Data DPT Kab. Bulukumba'),
          const SizedBox(height: 10),
          _infoBox(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Sumber: KPU Kab. Bulukumba (Pilkada 2024)',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF9AA3AE), fontStyle: FontStyle.italic),
                ),
              ),
              _infoRow('Total DPT', NumberFormat.decimalPattern('id').format(DptBulukumba.totalDpt)),
              _infoRow('Total TPS', NumberFormat.decimalPattern('id').format(DptBulukumba.totalTps)),
              _infoRow('Rata-rata per TPS', '${DptBulukumba.rataRataPerTps.toStringAsFixed(0)} pemilih'),
              const Divider(height: 16),
              ...DptBulukumba.perKecamatan.map((d) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(d.kecamatan, style: const TextStyle(fontSize: 12.5))),
                    Expanded(flex: 2, child: Text(NumberFormat.decimalPattern('id').format(d.dpt), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600))),
                    Expanded(child: Text('${d.tps} TPS', style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)))),
                  ],
                ),
              )),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Info Aplikasi'),
          const SizedBox(height: 10),
          _infoBox(
            children: [
              _infoRow('Versi', '1.0.0'),
              _infoRow('Database', 'SQLite lokal (offline-first)'),
              _infoRow('Platform', 'Android / Windows / Web'),
              _infoRow('Dapil', '${BulukumbaData.dapilList.length} dapil'),
              _infoRow('Kecamatan', '${BulukumbaData.kecamatanList.length} kecamatan'),
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildField(String label, IconData icon, TextEditingController ctrl,
      {TextInputType? keyboardType}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.navy.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.navy, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                const SizedBox(height: 2),
                TextField(
                  controller: ctrl,
                  keyboardType: keyboardType,
                  decoration: const InputDecoration(
                      isDense: true, border: InputBorder.none,
                      contentPadding: EdgeInsets.zero),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _saveAll(AdminProvider admin) {
    admin.saveSetting('team_name', _teamNameCtrl.text.trim());
    admin.saveSetting('main_candidate', _candidateCtrl.text.trim());
    admin.saveSetting('target_vote', _targetCtrl.text.trim());
    admin.saveSetting('region', _regionCtrl.text.trim());
    admin.saveSetting('province', _provinceCtrl.text.trim());
    admin.saveSetting('election_year', _yearCtrl.text.trim());
    admin.saveSetting('election_type', _electionTypeCtrl.text.trim());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan berhasil disimpan'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(
                      color: Color(0xFF6B7280), fontSize: 13))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _infoBox({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.navy.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
