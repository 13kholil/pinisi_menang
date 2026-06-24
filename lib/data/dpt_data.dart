class DptKecamatan {
  final String kecamatan;
  final int dpt;
  final int tps;

  const DptKecamatan({
    required this.kecamatan,
    required this.dpt,
    required this.tps,
  });
}

class DptBulukumba {
  static const totalDpt = 344983;
  static const totalTps = 684;

  static const List<DptKecamatan> perKecamatan = [
    DptKecamatan(kecamatan: 'Gantarang', dpt: 63979, tps: 127),
    DptKecamatan(kecamatan: 'Ujung Bulu', dpt: 36070, tps: 70),
    DptKecamatan(kecamatan: 'Ujung Loe', dpt: 36537, tps: 72),
    DptKecamatan(kecamatan: 'Bonto Bahari', dpt: 22226, tps: 44),
    DptKecamatan(kecamatan: 'Bontotiro', dpt: 21733, tps: 43),
    DptKecamatan(kecamatan: 'Herlang', dpt: 22446, tps: 45),
    DptKecamatan(kecamatan: 'Kajang', dpt: 38754, tps: 77),
    DptKecamatan(kecamatan: 'Bulukumpa', dpt: 42074, tps: 83),
    DptKecamatan(kecamatan: 'Kindang', dpt: 26080, tps: 52),
    DptKecamatan(kecamatan: 'Rilau Ale', dpt: 33975, tps: 67),
  ];

  static double get rataRataPerTps => totalDpt / totalTps;
}
