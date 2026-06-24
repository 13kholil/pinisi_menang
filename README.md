# Pinisi Menang

Aplikasi mobile untuk tim pemenangan calon anggota DPRD di Kabupaten Bulukumba. Dibangun dengan Flutter, offline-first (SQLite lokal), karena sinyal di sebagian besar kecamatan/desa di Bulukumba sering tidak stabil saat tim turun lapangan.

## 5 Modul Utama

1. **Pemetaan Wilayah & Target Suara** — data agregat per desa (estimasi DPT, simpatisan, target suara), bukan data pemilih individual.
2. **Tim Pemenangan** — database relawan/koordinator + pembagian tugas.
3. **Real Count Suara** — input hasil per TPS oleh saksi, rekap otomatis dengan grafik per partai dan progres per dapil.
4. **Materi Kampanye** — galeri poster/foto/video kandidat, bisa dibagikan langsung ke WhatsApp dll.
5. **Laporan Lapangan** — relawan lapor kegiatan harian dengan foto + lokasi GPS sebagai bukti.

## Mengapa Data Pemilih Berbasis Desa, Bukan Per-Orang?

Aplikasi ini sengaja **tidak** menyimpan data pemilih individual (nama, NIK, alamat per orang) seperti yang ada di DPT resmi KPU. Modul "Pemetaan Wilayah" hanya mencatat angka agregat per desa/kelurahan (estimasi jumlah DPT, jumlah simpatisan, target suara). Pertimbangannya:

- DPT resmi bersifat rahasia dan penggunaannya diatur ketat oleh KPU; menyalin data pemilih per-individu ke aplikasi pihak ketiga berisiko hukum.
- UU Pelindungan Data Pribadi (UU PDP) mewajibkan perlindungan ekstra untuk data personal seperti ini, apalagi jika tersimpan di HP relawan yang bisa hilang/dicuri.
- Untuk strategi kampanye, data agregat per desa biasanya sudah cukup untuk menentukan kecamatan/desa mana yang perlu digarap lebih intensif — tidak perlu data per-individu.

Jika tim pemenangan tetap memerlukan analisis berbasis data pemilih per-individu, sebaiknya itu dilakukan lewat jalur resmi (Sipol/Silon KPU) dengan kontrol akses yang sesuai, bukan disalin ke aplikasi seperti ini.

## ⚠️ Data Kabupaten Bulukumba Perlu Diverifikasi Ulang

Data dapil, jumlah kursi, estimasi TPS, dan daftar desa di `lib/data/bulukumba_data.dart` disusun dari hasil riset web untuk siklus Pilkada/Pileg 2024. Sebelum dipakai untuk pemilu berikutnya:

- Cek ulang pembagian dapil & jumlah kursi ke KPU Kabupaten Bulukumba (bisa berubah tiap siklus).
- Jumlah TPS adalah estimasi 2024 dan akan berbeda di pemilu berikutnya — sebaiknya diupdate lewat aplikasi sendiri (CRUD), bukan ditulis ulang di kode.
- Sebagian daftar desa per kecamatan masih berupa data perwakilan/placeholder karena belum semua kecamatan punya data desa lengkap dari sumber yang diakses. Semua data ini bisa diedit/ditambah langsung di dalam aplikasi (lewat menu tambah data), jadi tidak perlu compile ulang untuk perbaikan data.

## Cara Menjalankan

Pastikan Flutter SDK sudah terpasang (`flutter doctor` tidak menunjukkan error untuk Android/iOS).

```bash
cd pinisi_menang

# 1. Generate folder platform native (android/, ios/) — belum disertakan
#    di paket ini supaya tidak ada konfigurasi native yang belum teruji.
#    Perintah ini AMAN dijalankan, tidak akan menimpa folder lib/ atau pubspec.yaml yang sudah ada.
flutter create .

# 2. Install dependency
flutter pub get

# 3. Jalankan di emulator/device yang sudah terkoneksi
flutter run
```

### Tambahkan Izin di Android

Setelah `flutter create .`, buka `android/app/src/main/AndroidManifest.xml`, tambahkan baris berikut di dalam tag `<manifest>` (sejajar dengan tag `<application>`):

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### Tambahkan Izin di iOS

Buka `ios/Runner/Info.plist`, tambahkan key berikut di dalam tag `<dict>` utama:

```xml
<key>NSCameraUsageDescription</key>
<string>Dipakai untuk memotret materi kampanye dan bukti laporan lapangan.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Dipakai untuk memilih foto dari galeri sebagai materi kampanye.</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Dipakai untuk menandai lokasi GPS saat relawan membuat laporan lapangan.</string>
```

## Catatan Teknis

- **State management:** Provider.
- **Database:** SQLite lokal (sqflite) — semua data tersimpan di HP, tidak ada server/cloud, sehingga tetap berfungsi tanpa internet.
- **Belum diverifikasi build:** kode ditulis manual di lingkungan tanpa akses ke pub.dev dan tanpa Flutter SDK terpasang, sehingga `flutter pub get`/`flutter run` belum pernah benar-benar dijalankan terhadap source ini. Cek struktur kurung/tanda kutip sudah dilakukan secara manual, tapi tetap mungkin ada typo kecil yang baru kelihatan saat compile pertama — kabari kalau ada error supaya bisa langsung diperbaiki.
- Folder `android/` dan `ios/` sengaja tidak disertakan dalam paket ini; jalankan `flutter create .` untuk men-generate-nya sesuai versi Flutter SDK di komputer Anda sendiri (lebih aman daripada menyertakan konfigurasi native yang tidak teruji).
