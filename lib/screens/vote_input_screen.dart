import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../data/bulukumba_data.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';

class VoteInputScreen extends StatefulWidget {
  final TpsEntry tps;
  const VoteInputScreen({super.key, required this.tps});

  @override
  State<VoteInputScreen> createState() => _VoteInputScreenState();
}

class _VoteInputScreenState extends State<VoteInputScreen> {
  final Map<String, TextEditingController> _partyCtrls = {};
  final _kandidatCtrl = TextEditingController();
  final _tidakSahCtrl = TextEditingController();
  VoteCountEntry? _existing;

  @override
  void initState() {
    super.initState();
    for (final p in BulukumbaData.partaiList) {
      _partyCtrls[p] = TextEditingController(text: '0');
    }
    final votes = context.read<VoteCountProvider>();
    final found = votes.items.where((e) => e.tpsId == widget.tps.id);
    if (found.isNotEmpty) {
      _existing = found.first;
      _existing!.suaraPartai.forEach((k, v) {
        _partyCtrls[k]?.text = '$v';
      });
      _kandidatCtrl.text = '${_existing!.suaraKandidatKita}';
      _tidakSahCtrl.text = '${_existing!.suaraTidakSah}';
    }
  }

  @override
  void dispose() {
    for (final c in _partyCtrls.values) {
      c.dispose();
    }
    _kandidatCtrl.dispose();
    _tidakSahCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final readOnly = _existing != null;
    final totalSementara = _partyCtrls.values
        .fold<int>(0, (a, c) => a + (int.tryParse(c.text) ?? 0));

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.tps.namaTps} • ${widget.tps.desa}'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.navy.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              readOnly
                  ? 'Hasil TPS ini sudah pernah diinput. Ubah angka lalu simpan ulang jika ada koreksi.'
                  : 'Masukkan jumlah suara sah tiap partai sesuai Formulir C1 di TPS ini.',
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
            ),
          ),
          const SizedBox(height: 14),
          const Text('Suara Kandidat Kita', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          TextField(
            controller: _kandidatCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Jumlah suara untuk kandidat kita',
              filled: true,
              fillColor: AppColors.gold.withOpacity(0.12),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 18),
          const Text('Suara Sah per Partai', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ...BulukumbaData.partaiList.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(width: 100, child: Text(p, style: const TextStyle(fontWeight: FontWeight.w600))),
                    Expanded(
                      child: TextField(
                        controller: _partyCtrls[p],
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 8),
          TextField(
            controller: _tidakSahCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Suara tidak sah'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('Total suara sah sementara: $totalSementara',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.teal)),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              child: const Text('Simpan Hasil TPS'),
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    final Map<String, int> partai = {};
    for (final p in BulukumbaData.partaiList) {
      partai[p] = int.tryParse(_partyCtrls[p]!.text) ?? 0;
    }
    final entry = VoteCountEntry(
      id: _existing?.id ?? const Uuid().v4(),
      tpsId: widget.tps.id,
      namaTps: widget.tps.namaTps,
      kecamatan: widget.tps.kecamatan,
      desa: widget.tps.desa,
      dapil: widget.tps.dapil,
      suaraPartai: partai,
      suaraKandidatKita: int.tryParse(_kandidatCtrl.text) ?? 0,
      suaraTidakSah: int.tryParse(_tidakSahCtrl.text) ?? 0,
      waktuInput: DateTime.now(),
      inputOlehNama: widget.tps.saksiNama.isEmpty ? 'Admin' : widget.tps.saksiNama,
    );
    context.read<VoteCountProvider>().add(entry);
    Navigator.pop(context);
  }
}
