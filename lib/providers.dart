import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'db_helper.dart';
import 'models.dart';

const _uuid = Uuid();

class VolunteerProvider extends ChangeNotifier {
  final List<Volunteer> _items = [];
  List<Volunteer> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final rows = await DbHelper.instance.queryAll('volunteers', orderBy: 'createdAt DESC');
    _items..clear()..addAll(rows.map(Volunteer.fromMap));
    notifyListeners();
  }

  Future<void> add({
    required String nama,
    required String noHp,
    required String kecamatan,
    required String desa,
    required String peran,
  }) async {
    final v = Volunteer(
      id: _uuid.v4(),
      nama: nama,
      noHp: noHp,
      kecamatan: kecamatan,
      desa: desa,
      peran: peran,
      createdAt: DateTime.now(),
    );
    await DbHelper.instance.insert('volunteers', v.toMap());
    _items.insert(0, v);
    notifyListeners();
  }

  Future<void> remove(String id) async {
    await DbHelper.instance.delete('volunteers', id);
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  int countByKecamatan(String kecamatan) =>
      _items.where((e) => e.kecamatan == kecamatan).length;
}

class AreaTargetProvider extends ChangeNotifier {
  final List<AreaTarget> _items = [];
  List<AreaTarget> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final rows = await DbHelper.instance.queryAll('area_targets');
    _items..clear()..addAll(rows.map(AreaTarget.fromMap));
    notifyListeners();
  }

  Future<void> upsert({
    String? id,
    required String kecamatan,
    required String desa,
    required int estimasiDpt,
    required int targetSuara,
    required int jumlahSimpatisan,
    required String catatan,
  }) async {
    final item = AreaTarget(
      id: id ?? _uuid.v4(),
      kecamatan: kecamatan,
      desa: desa,
      estimasiDpt: estimasiDpt,
      targetSuara: targetSuara,
      jumlahSimpatisan: jumlahSimpatisan,
      catatan: catatan,
    );
    await DbHelper.instance.insert('area_targets', item.toMap());
    _items.removeWhere((e) => e.id == item.id);
    _items.add(item);
    notifyListeners();
  }

  Future<void> remove(String id) async {
    await DbHelper.instance.delete('area_targets', id);
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  int get totalTargetSuara => _items.fold(0, (a, b) => a + b.targetSuara);
  int get totalEstimasiDpt => _items.fold(0, (a, b) => a + b.estimasiDpt);
}

class TaskProvider extends ChangeNotifier {
  final List<TaskItem> _items = [];
  List<TaskItem> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final rows = await DbHelper.instance.queryAll('tasks', orderBy: 'tanggal ASC');
    _items..clear()..addAll(rows.map(TaskItem.fromMap));
    notifyListeners();
  }

  Future<void> add({
    required String judul,
    required String deskripsi,
    required String penanggungJawabId,
    required String penanggungJawabNama,
    required DateTime tanggal,
  }) async {
    final t = TaskItem(
      id: _uuid.v4(),
      judul: judul,
      deskripsi: deskripsi,
      penanggungJawabId: penanggungJawabId,
      penanggungJawabNama: penanggungJawabNama,
      tanggal: tanggal,
      selesai: false,
    );
    await DbHelper.instance.insert('tasks', t.toMap());
    _items.add(t);
    notifyListeners();
  }

  Future<void> toggleDone(String id) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final updated = _items[idx].copyWith(selesai: !_items[idx].selesai);
    await DbHelper.instance.update('tasks', id, updated.toMap());
    _items[idx] = updated;
    notifyListeners();
  }

  Future<void> remove(String id) async {
    await DbHelper.instance.delete('tasks', id);
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}

class TpsProvider extends ChangeNotifier {
  final List<TpsEntry> _items = [];
  List<TpsEntry> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final rows = await DbHelper.instance.queryAll('tps', orderBy: 'kecamatan, desa, namaTps');
    _items..clear()..addAll(rows.map(TpsEntry.fromMap));
    notifyListeners();
  }

  Future<void> add(TpsEntry t) async {
    await DbHelper.instance.insert('tps', t.toMap());
    _items.add(t);
    notifyListeners();
  }

  Future<void> assignSaksi(String tpsId, String saksiId, String saksiNama) async {
    final idx = _items.indexWhere((e) => e.id == tpsId);
    if (idx == -1) return;
    _items[idx].saksiId = saksiId;
    _items[idx].saksiNama = saksiNama;
    await DbHelper.instance.update('tps', tpsId, _items[idx].toMap());
    notifyListeners();
  }

  Future<void> remove(String id) async {
    await DbHelper.instance.delete('tps', id);
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  List<TpsEntry> byDapil(String dapil) => _items.where((e) => e.dapil == dapil).toList();
}

class VoteCountProvider extends ChangeNotifier {
  final List<VoteCountEntry> _items = [];
  List<VoteCountEntry> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final rows = await DbHelper.instance.queryAll('vote_counts', orderBy: 'waktuInput DESC');
    _items..clear()..addAll(rows.map(VoteCountEntry.fromMap));
    notifyListeners();
  }

  Future<void> add(VoteCountEntry v) async {
    await DbHelper.instance.insert('vote_counts', v.toMap());
    _items.removeWhere((e) => e.tpsId == v.tpsId); // satu TPS = satu entri rekap
    _items.insert(0, v);
    notifyListeners();
  }

  bool isTpsReported(String tpsId) => _items.any((e) => e.tpsId == tpsId);

  Map<String, int> totalSuaraPartai() {
    final Map<String, int> totals = {};
    for (final v in _items) {
      v.suaraPartai.forEach((party, count) {
        totals[party] = (totals[party] ?? 0) + count;
      });
    }
    return totals;
  }

  int get totalSuaraKandidatKita =>
      _items.fold(0, (a, b) => a + b.suaraKandidatKita);

  int reportedTpsCountInDapil(String dapil) =>
      _items.where((e) => e.dapil == dapil).length;
}

class MaterialProvider extends ChangeNotifier {
  final List<CampaignMaterial> _items = [];
  List<CampaignMaterial> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final rows = await DbHelper.instance.queryAll('materials', orderBy: 'createdAt DESC');
    _items..clear()..addAll(rows.map(CampaignMaterial.fromMap));
    notifyListeners();
  }

  Future<void> add({
    required String judul,
    required String kategori,
    required String deskripsi,
    String? fotoPath,
  }) async {
    final m = CampaignMaterial(
      id: _uuid.v4(),
      judul: judul,
      kategori: kategori,
      deskripsi: deskripsi,
      fotoPath: fotoPath,
      createdAt: DateTime.now(),
    );
    await DbHelper.instance.insert('materials', m.toMap());
    _items.insert(0, m);
    notifyListeners();
  }

  Future<void> remove(String id) async {
    await DbHelper.instance.delete('materials', id);
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}

class ReportProvider extends ChangeNotifier {
  final List<FieldReport> _items = [];
  List<FieldReport> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final rows = await DbHelper.instance.queryAll('field_reports', orderBy: 'waktu DESC');
    _items..clear()..addAll(rows.map(FieldReport.fromMap));
    notifyListeners();
  }

  Future<void> add(FieldReport r) async {
    await DbHelper.instance.insert('field_reports', r.toMap());
    _items.insert(0, r);
    notifyListeners();
  }

  Future<void> remove(String id) async {
    await DbHelper.instance.delete('field_reports', id);
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  int get todayCount {
    final now = DateTime.now();
    return _items
        .where((e) =>
            e.waktu.year == now.year && e.waktu.month == now.month && e.waktu.day == now.day)
        .length;
  }
}
