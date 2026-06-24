import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Database lokal (SQLite). Dipilih offline-first karena relawan & saksi
/// sering bertugas di area dengan sinyal internet lemah/putus-putus,
/// terutama di kecamatan pegunungan/pesisir Bulukumba.
class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = kIsWeb
        ? 'pinisi_menang.db'
        : p.join((await getApplicationDocumentsDirectory()).path, 'pinisi_menang.db');
    return openDatabase(
      dbPath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE volunteers (
            id TEXT PRIMARY KEY,
            nama TEXT, noHp TEXT, kecamatan TEXT, desa TEXT,
            peran TEXT, createdAt TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE area_targets (
            id TEXT PRIMARY KEY,
            kecamatan TEXT, desa TEXT, estimasiDpt INTEGER,
            targetSuara INTEGER, jumlahSimpatisan INTEGER, catatan TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE tasks (
            id TEXT PRIMARY KEY,
            judul TEXT, deskripsi TEXT,
            penanggungJawabId TEXT, penanggungJawabNama TEXT,
            tanggal TEXT, selesai INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE tps (
            id TEXT PRIMARY KEY,
            namaTps TEXT, kecamatan TEXT, desa TEXT, dapil TEXT,
            saksiId TEXT, saksiNama TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE vote_counts (
            id TEXT PRIMARY KEY,
            tpsId TEXT, namaTps TEXT, kecamatan TEXT, desa TEXT, dapil TEXT,
            suaraPartaiJson TEXT, suaraKandidatKita INTEGER,
            suaraTidakSah INTEGER, waktuInput TEXT, inputOlehNama TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE materials (
            id TEXT PRIMARY KEY,
            judul TEXT, kategori TEXT, deskripsi TEXT,
            fotoPath TEXT, createdAt TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE field_reports (
            id TEXT PRIMARY KEY,
            relawanId TEXT, relawanNama TEXT, kecamatan TEXT, desa TEXT,
            kegiatan TEXT, catatan TEXT, fotoPath TEXT,
            lat REAL, lng REAL, waktu TEXT
          )
        ''');
        await _createAdminTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createAdminTables(db);
        }
      },
    );
  }

  // ---- Generic helpers ----
  Future<void> insert(String table, Map<String, Object?> values) async {
    final database = await db;
    await database.insert(table, values,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> update(String table, String id, Map<String, Object?> values) async {
    final database = await db;
    await database.update(table, values, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(String table, String id) async {
    final database = await db;
    await database.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> queryAll(String table, {String? orderBy}) async {
    final database = await db;
    return database.query(table, orderBy: orderBy);
  }

  // ---- Admin helpers ----
  Future<Map<String, String>> getAllSettings() async {
    final rows = await queryAll('app_settings');
    return {for (final r in rows) r['key'] as String: r['value'] as String};
  }

  Future<void> saveSetting(String key, String value) async {
    final database = await db;
    await database.insert('app_settings', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> _createAdminTables(Database db) async {
    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE candidates (
        id TEXT PRIMARY KEY,
        nama TEXT, fotoPath TEXT, nomorUrut INTEGER,
        dapil TEXT, visiMisi TEXT, status TEXT, aktif INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE parties (
        id TEXT PRIMARY KEY,
        nama TEXT, logoPath TEXT, warna TEXT,
        nomorUrut INTEGER, ketuaDaerah TEXT, aktif INTEGER
      )
    ''');
  }
}
