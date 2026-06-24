// Kumpulan model data aplikasi Pinisi Menang.
// Semua model punya toMap()/fromMap() supaya mudah disimpan ke SQLite.

class AppSetting {
  final String key;
  final String value;

  AppSetting({required this.key, required this.value});

  Map<String, Object?> toMap() => {'key': key, 'value': value};

  factory AppSetting.fromMap(Map<String, Object?> m) => AppSetting(
        key: m['key'] as String,
        value: m['value'] as String,
      );
}

class Candidate {
  final String id;
  final String nama;
  final String? fotoPath;
  final int nomorUrut;
  final String dapil; // Dapil Bulukumba 1-5
  final String visiMisi;
  final String status; // Petahana, Penantang, Calon Baru
  final bool aktif;

  Candidate({
    required this.id,
    required this.nama,
    this.fotoPath,
    required this.nomorUrut,
    required this.dapil,
    this.visiMisi = '',
    this.status = 'Calon Baru',
    this.aktif = true,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'nama': nama,
        'fotoPath': fotoPath,
        'nomorUrut': nomorUrut,
        'dapil': dapil,
        'visiMisi': visiMisi,
        'status': status,
        'aktif': aktif ? 1 : 0,
      };

  factory Candidate.fromMap(Map<String, Object?> m) => Candidate(
        id: m['id'] as String,
        nama: m['nama'] as String,
        fotoPath: m['fotoPath'] as String?,
        nomorUrut: m['nomorUrut'] as int,
        dapil: m['dapil'] as String,
        visiMisi: m['visiMisi'] as String? ?? '',
        status: m['status'] as String? ?? 'Calon Baru',
        aktif: (m['aktif'] as int? ?? 1) == 1,
      );
}

class Party {
  final String id;
  final String nama;
  final String? logoPath;
  final String warna; // hex color string, misal "#FF0000"
  final int nomorUrut;
  final String ketuaDaerah;
  final bool aktif;

  Party({
    required this.id,
    required this.nama,
    this.logoPath,
    this.warna = '#9AA3AE',
    required this.nomorUrut,
    this.ketuaDaerah = '',
    this.aktif = true,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'nama': nama,
        'logoPath': logoPath,
        'warna': warna,
        'nomorUrut': nomorUrut,
        'ketuaDaerah': ketuaDaerah,
        'aktif': aktif ? 1 : 0,
      };

  factory Party.fromMap(Map<String, Object?> m) => Party(
        id: m['id'] as String,
        nama: m['nama'] as String,
        logoPath: m['logoPath'] as String?,
        warna: m['warna'] as String? ?? '#9AA3AE',
        nomorUrut: m['nomorUrut'] as int,
        ketuaDaerah: m['ketuaDaerah'] as String? ?? '',
        aktif: (m['aktif'] as int? ?? 1) == 1,
      );
}

class Volunteer {
  final String id;
  final String nama;
  final String noHp;
  final String kecamatan;
  final String desa;
  final String peran; // Koordinator Kecamatan, Koordinator Desa, Relawan, Saksi
  final DateTime createdAt;

  Volunteer({
    required this.id,
    required this.nama,
    required this.noHp,
    required this.kecamatan,
    required this.desa,
    required this.peran,
    required this.createdAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'nama': nama,
        'noHp': noHp,
        'kecamatan': kecamatan,
        'desa': desa,
        'peran': peran,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Volunteer.fromMap(Map<String, Object?> m) => Volunteer(
        id: m['id'] as String,
        nama: m['nama'] as String,
        noHp: m['noHp'] as String,
        kecamatan: m['kecamatan'] as String,
        desa: m['desa'] as String,
        peran: m['peran'] as String,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}

class AreaTarget {
  final String id;
  final String kecamatan;
  final String desa;
  final int estimasiDpt; // estimasi jumlah pemilih di area ini
  final int targetSuara; // target suara untuk kandidat kita
  final int jumlahSimpatisan; // jumlah simpatisan/relawan yang sudah terdata
  final String catatan;

  AreaTarget({
    required this.id,
    required this.kecamatan,
    required this.desa,
    required this.estimasiDpt,
    required this.targetSuara,
    required this.jumlahSimpatisan,
    required this.catatan,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'kecamatan': kecamatan,
        'desa': desa,
        'estimasiDpt': estimasiDpt,
        'targetSuara': targetSuara,
        'jumlahSimpatisan': jumlahSimpatisan,
        'catatan': catatan,
      };

  factory AreaTarget.fromMap(Map<String, Object?> m) => AreaTarget(
        id: m['id'] as String,
        kecamatan: m['kecamatan'] as String,
        desa: m['desa'] as String,
        estimasiDpt: m['estimasiDpt'] as int,
        targetSuara: m['targetSuara'] as int,
        jumlahSimpatisan: m['jumlahSimpatisan'] as int,
        catatan: m['catatan'] as String,
      );
}

class TaskItem {
  final String id;
  final String judul;
  final String deskripsi;
  final String penanggungJawabId; // id Volunteer
  final String penanggungJawabNama;
  final DateTime tanggal;
  final bool selesai;

  TaskItem({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.penanggungJawabId,
    required this.penanggungJawabNama,
    required this.tanggal,
    required this.selesai,
  });

  TaskItem copyWith({bool? selesai}) => TaskItem(
        id: id,
        judul: judul,
        deskripsi: deskripsi,
        penanggungJawabId: penanggungJawabId,
        penanggungJawabNama: penanggungJawabNama,
        tanggal: tanggal,
        selesai: selesai ?? this.selesai,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'judul': judul,
        'deskripsi': deskripsi,
        'penanggungJawabId': penanggungJawabId,
        'penanggungJawabNama': penanggungJawabNama,
        'tanggal': tanggal.toIso8601String(),
        'selesai': selesai ? 1 : 0,
      };

  factory TaskItem.fromMap(Map<String, Object?> m) => TaskItem(
        id: m['id'] as String,
        judul: m['judul'] as String,
        deskripsi: m['deskripsi'] as String,
        penanggungJawabId: m['penanggungJawabId'] as String,
        penanggungJawabNama: m['penanggungJawabNama'] as String,
        tanggal: DateTime.parse(m['tanggal'] as String),
        selesai: (m['selesai'] as int) == 1,
      );
}

class TpsEntry {
  final String id;
  final String namaTps; // contoh: TPS 01
  final String kecamatan;
  final String desa;
  final String dapil;
  String saksiId; // id Volunteer yang ditugaskan, "" jika belum ada
  String saksiNama;

  TpsEntry({
    required this.id,
    required this.namaTps,
    required this.kecamatan,
    required this.desa,
    required this.dapil,
    this.saksiId = '',
    this.saksiNama = '',
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'namaTps': namaTps,
        'kecamatan': kecamatan,
        'desa': desa,
        'dapil': dapil,
        'saksiId': saksiId,
        'saksiNama': saksiNama,
      };

  factory TpsEntry.fromMap(Map<String, Object?> m) => TpsEntry(
        id: m['id'] as String,
        namaTps: m['namaTps'] as String,
        kecamatan: m['kecamatan'] as String,
        desa: m['desa'] as String,
        dapil: m['dapil'] as String,
        saksiId: m['saksiId'] as String? ?? '',
        saksiNama: m['saksiNama'] as String? ?? '',
      );
}

class VoteCountEntry {
  final String id;
  final String tpsId;
  final String namaTps;
  final String kecamatan;
  final String desa;
  final String dapil;
  final Map<String, int> suaraPartai; // nama partai -> jumlah suara
  final int suaraKandidatKita; // suara untuk caleg yang didukung tim ini
  final int suaraTidakSah;
  final DateTime waktuInput;
  final String inputOlehNama;

  VoteCountEntry({
    required this.id,
    required this.tpsId,
    required this.namaTps,
    required this.kecamatan,
    required this.desa,
    required this.dapil,
    required this.suaraPartai,
    required this.suaraKandidatKita,
    required this.suaraTidakSah,
    required this.waktuInput,
    required this.inputOlehNama,
  });

  int get totalSuaraSah =>
      suaraPartai.values.fold(0, (a, b) => a + b);

  Map<String, Object?> toMap() => {
        'id': id,
        'tpsId': tpsId,
        'namaTps': namaTps,
        'kecamatan': kecamatan,
        'desa': desa,
        'dapil': dapil,
        'suaraPartaiJson': suaraPartai.entries.map((e) => '${e.key}=${e.value}').join(';'),
        'suaraKandidatKita': suaraKandidatKita,
        'suaraTidakSah': suaraTidakSah,
        'waktuInput': waktuInput.toIso8601String(),
        'inputOlehNama': inputOlehNama,
      };

  factory VoteCountEntry.fromMap(Map<String, Object?> m) {
    final raw = (m['suaraPartaiJson'] as String? ?? '');
    final Map<String, int> partai = {};
    if (raw.isNotEmpty) {
      for (final pair in raw.split(';')) {
        final parts = pair.split('=');
        if (parts.length == 2) {
          partai[parts[0]] = int.tryParse(parts[1]) ?? 0;
        }
      }
    }
    return VoteCountEntry(
      id: m['id'] as String,
      tpsId: m['tpsId'] as String,
      namaTps: m['namaTps'] as String,
      kecamatan: m['kecamatan'] as String,
      desa: m['desa'] as String,
      dapil: m['dapil'] as String,
      suaraPartai: partai,
      suaraKandidatKita: m['suaraKandidatKita'] as int,
      suaraTidakSah: m['suaraTidakSah'] as int,
      waktuInput: DateTime.parse(m['waktuInput'] as String),
      inputOlehNama: m['inputOlehNama'] as String,
    );
  }
}

class CampaignMaterial {
  final String id;
  final String judul;
  final String kategori; // Poster, Video, Program Kerja, Lainnya
  final String deskripsi;
  final String? fotoPath;
  final DateTime createdAt;

  CampaignMaterial({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.deskripsi,
    required this.fotoPath,
    required this.createdAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'judul': judul,
        'kategori': kategori,
        'deskripsi': deskripsi,
        'fotoPath': fotoPath,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CampaignMaterial.fromMap(Map<String, Object?> m) => CampaignMaterial(
        id: m['id'] as String,
        judul: m['judul'] as String,
        kategori: m['kategori'] as String,
        deskripsi: m['deskripsi'] as String,
        fotoPath: m['fotoPath'] as String?,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}

class FieldReport {
  final String id;
  final String relawanId;
  final String relawanNama;
  final String kecamatan;
  final String desa;
  final String kegiatan;
  final String catatan;
  final String? fotoPath;
  final double? lat;
  final double? lng;
  final DateTime waktu;

  FieldReport({
    required this.id,
    required this.relawanId,
    required this.relawanNama,
    required this.kecamatan,
    required this.desa,
    required this.kegiatan,
    required this.catatan,
    required this.fotoPath,
    required this.lat,
    required this.lng,
    required this.waktu,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'relawanId': relawanId,
        'relawanNama': relawanNama,
        'kecamatan': kecamatan,
        'desa': desa,
        'kegiatan': kegiatan,
        'catatan': catatan,
        'fotoPath': fotoPath,
        'lat': lat,
        'lng': lng,
        'waktu': waktu.toIso8601String(),
      };

  factory FieldReport.fromMap(Map<String, Object?> m) => FieldReport(
        id: m['id'] as String,
        relawanId: m['relawanId'] as String,
        relawanNama: m['relawanNama'] as String,
        kecamatan: m['kecamatan'] as String,
        desa: m['desa'] as String,
        kegiatan: m['kegiatan'] as String,
        catatan: m['catatan'] as String,
        fotoPath: m['fotoPath'] as String?,
        lat: m['lat'] as double?,
        lng: m['lng'] as double?,
        waktu: DateTime.parse(m['waktu'] as String),
      );
}
