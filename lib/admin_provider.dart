import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'db_helper.dart';
import 'models.dart';

const _uuid = Uuid();

class AdminProvider extends ChangeNotifier {
  List<Candidate> _candidates = [];
  List<Party> _parties = [];
  Map<String, String> _settings = {};

  List<Candidate> get candidates => List.unmodifiable(_candidates);
  List<Party> get parties => List.unmodifiable(_parties);
  Map<String, String> get settings => Map.unmodifiable(_settings);

  Future<void> load() async {
    await Future.wait([
      _loadCandidates(),
      _loadParties(),
      _loadSettings(),
    ]);
    notifyListeners();
  }

  // ---- Kandidat ----
  Future<void> _loadCandidates() async {
    final rows = await DbHelper.instance.queryAll('candidates', orderBy: 'nomorUrut ASC');
    _candidates = rows.map(Candidate.fromMap).toList();
  }

  Future<void> addCandidate({
    required String nama,
    String? fotoPath,
    required int nomorUrut,
    required String dapil,
    String visiMisi = '',
    String status = 'Calon Baru',
  }) async {
    final c = Candidate(
      id: _uuid.v4(),
      nama: nama,
      fotoPath: fotoPath,
      nomorUrut: nomorUrut,
      dapil: dapil,
      visiMisi: visiMisi,
      status: status,
    );
    await DbHelper.instance.insert('candidates', c.toMap());
    _candidates.add(c);
    notifyListeners();
  }

  Future<void> updateCandidate(Candidate c) async {
    await DbHelper.instance.update('candidates', c.id, c.toMap());
    final idx = _candidates.indexWhere((e) => e.id == c.id);
    if (idx >= 0) _candidates[idx] = c;
    notifyListeners();
  }

  Future<void> deleteCandidate(String id) async {
    await DbHelper.instance.delete('candidates', id);
    _candidates.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ---- Partai ----
  Future<void> _loadParties() async {
    final rows = await DbHelper.instance.queryAll('parties', orderBy: 'nomorUrut ASC');
    _parties = rows.map(Party.fromMap).toList();
  }

  Future<void> addParty({
    required String nama,
    String? logoPath,
    String warna = '#9AA3AE',
    required int nomorUrut,
    String ketuaDaerah = '',
  }) async {
    final p = Party(
      id: _uuid.v4(),
      nama: nama,
      logoPath: logoPath,
      warna: warna,
      nomorUrut: nomorUrut,
      ketuaDaerah: ketuaDaerah,
    );
    await DbHelper.instance.insert('parties', p.toMap());
    _parties.add(p);
    notifyListeners();
  }

  Future<void> updateParty(Party p) async {
    await DbHelper.instance.update('parties', p.id, p.toMap());
    final idx = _parties.indexWhere((e) => e.id == p.id);
    if (idx >= 0) _parties[idx] = p;
    notifyListeners();
  }

  Future<void> deleteParty(String id) async {
    await DbHelper.instance.delete('parties', id);
    _parties.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ---- Pengaturan ----
  Future<void> _loadSettings() async {
    _settings = await DbHelper.instance.getAllSettings();
  }

  Future<void> saveSetting(String key, String value) async {
    await DbHelper.instance.saveSetting(key, value);
    _settings[key] = value;
    notifyListeners();
  }

  String getSetting(String key, [String fallback = '']) => _settings[key] ?? fallback;

  // ---- Password Admin ----
  bool verifyPassword(String input) {
    final stored = getSetting('admin_password', 'admin123');
    return input == stored;
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    if (!verifyPassword(oldPassword)) {
      throw Exception('Password lama salah');
    }
    await saveSetting('admin_password', newPassword);
  }

  Future<void> resetAll() async {
    final db = await DbHelper.instance.db;
    final tables = [
      'volunteers', 'area_targets', 'tasks', 'tps', 'vote_counts',
      'materials', 'field_reports', 'candidates', 'parties', 'app_settings',
    ];
    for (final t in tables) {
      await db.delete(t);
    }
    _candidates.clear();
    _parties.clear();
    _settings.clear();
    notifyListeners();
  }
}
