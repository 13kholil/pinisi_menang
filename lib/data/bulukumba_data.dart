// Data referensi Kabupaten Bulukumba, Sulawesi Selatan.
//
// Sumber: gabungan data KPU Bulukumba Pemilu 2024 (dapil, kursi, jumlah TPS)
// dan data administratif kecamatan/desa (Kemendagri & rilis media lokal).
// Beberapa angka (terutama jumlah TPS) bisa berubah setiap siklus pemilu,
// jadi data ini hanya SEED AWAL — semua bagian bisa ditambah/diubah langsung
// dari menu "Wilayah & TPS" di dalam aplikasi.

class Dapil {
  final String nama;
  final List<String> kecamatan;
  final int kursi;
  final int estimasiTps;

  const Dapil({
    required this.nama,
    required this.kecamatan,
    required this.kursi,
    required this.estimasiTps,
  });
}

class BulukumbaData {
  // 10 kecamatan di Kabupaten Bulukumba.
  static const List<String> kecamatanList = [
    'Ujung Bulu',
    'Ujung Loe',
    'Gantarang',
    'Kindang',
    'Bulukumpa',
    'Rilau Ale',
    'Herlang',
    'Kajang',
    'Bontobahari',
    'Bontotiro',
  ];

  // Pembagian 5 Daerah Pemilihan (Dapil) DPRD Kabupaten Bulukumba
  // beserta jumlah kursi hasil Pemilu 2024 (total 40 kursi).
  static const List<Dapil> dapilList = [
    Dapil(
      nama: 'Dapil Bulukumba 1',
      kecamatan: ['Ujung Bulu', 'Ujung Loe'],
      kursi: 9,
      estimasiTps: 254,
    ),
    Dapil(
      nama: 'Dapil Bulukumba 2',
      kecamatan: ['Gantarang', 'Kindang'],
      kursi: 10,
      estimasiTps: 323,
    ),
    Dapil(
      nama: 'Dapil Bulukumba 3',
      kecamatan: ['Bulukumpa', 'Rilau Ale'],
      kursi: 9,
      estimasiTps: 280,
    ),
    Dapil(
      nama: 'Dapil Bulukumba 4',
      kecamatan: ['Herlang', 'Kajang'],
      kursi: 7,
      estimasiTps: 223,
    ),
    Dapil(
      nama: 'Dapil Bulukumba 5',
      kecamatan: ['Bontobahari', 'Bontotiro'],
      kursi: 5,
      estimasiTps: 180,
    ),
  ];

  // Contoh desa/kelurahan per kecamatan sebagai data awal.
  // Daftar ini TIDAK lengkap 100% — silakan tambah desa lain lewat aplikasi.
  static const Map<String, List<String>> desaSeed = {
    'Ujung Bulu': ['Caile', 'Terang-Terang', 'Loka', 'Ela-Ela', 'Bintarore'],
    'Ujung Loe': [
      'Balleanging', 'Balong', 'Bijawang', 'Dannuang', 'Garanta',
      'Lonrong', 'Manjalling', 'Manyampa', 'Padang Loang', 'Salemba',
      'Seppang', 'Tamatto',
    ],
    'Gantarang': ['Bontomangape', 'Bontomangiring', 'Bukit Tinggi', 'Bonto Bahari', 'Bukit Harapan'],
    'Kindang': ['Borongrappoa', 'Tanah Toa', 'Bonto Bulaeng', 'Kindang', 'Garuntungan'],
    'Bulukumpa': [
      'Balang Taroang', 'Balla Saraja', 'Baruga Riattang', 'Barugae', 'Batulohe',
      'Bonto Bulaeng', 'Bonto Mangiring', 'Bonto Minasa', 'Bulo-Bulo', 'Jawi-Jawi',
      'Jojjolo', 'Kambuno', 'Salassae', 'Sapo Bonto', 'Tanete', 'Tibona',
    ],
    'Rilau Ale': ['Bonto Bulaeng', 'Tibona', 'Borongrappoa', 'Possi Tanah', 'Tugondeng'],
    'Herlang': ['Bonto Lebang', 'Garanta', 'Tritiro', 'Bontomangiring', 'Lembang'],
    'Kajang': ['Tana Toa', 'Lolisang', 'Possi Tanah', 'Pattiroang', 'Bonto Baji'],
    'Bontobahari': ['Tanah Beru', 'Bira', 'Ara', 'Lembanna', 'Sapolohe'],
    'Bontotiro': [
      'Eka Tiro', 'Bonto Sunggu', 'Bontomasila', 'Bontonyeleng', 'Bontoraja',
      'Dampang', 'Gattareng', 'Mariorennu', 'Mattekko', 'Polewali',
    ],
  };

  // 18 partai nasional peserta Pemilu 2024 (urutan nomor partai nasional).
  static const List<String> partaiList = [
    'PKB', 'Gerindra', 'PDIP', 'Golkar', 'NasDem', 'Partai Buruh',
    'Gelora', 'PKS', 'PKN', 'Hanura', 'Garuda', 'PAN',
    'PBB', 'Demokrat', 'PSI', 'Perindo', 'PPP', 'Ummat',
  ];

  static List<String> kecamatanByDapil(String dapilNama) {
    final d = dapilList.firstWhere((e) => e.nama == dapilNama,
        orElse: () => dapilList.first);
    return d.kecamatan;
  }

  static String dapilOfKecamatan(String kecamatan) {
    for (final d in dapilList) {
      if (d.kecamatan.contains(kecamatan)) return d.nama;
    }
    return '-';
  }
}
