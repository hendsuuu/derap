# Derap

Aplikasi pencatat olahraga dan kesehatan, dibuat dengan Flutter. Tiga jalur lintasan lari membentuk huruf D, dan bentuk yang sama dipakai untuk grafik harian, putaran lari, dan lencana.

Semua angka adalah data contoh. Tidak ada server, akun, sensor, atau GPS sungguhan.

[![Video singkat: layar pembuka, beranda, sesi lari, analitik, dan mode gelap](docs/preview/derap-preview.webp)](docs/preview/derap-preview.mp4)

Klik gambar untuk membuka video penuhnya.

| Beranda | Sesi latihan | Analitik | Tidur |
| --- | --- | --- | --- |
| ![Beranda](docs/screens/beranda.png) | ![Sesi latihan](docs/screens/sesi.png) | ![Analitik](docs/screens/analitik.png) | ![Tidur](docs/screens/tidur.png) |

## Isi aplikasi

- **Pembuka dan pengenalan**: tujuan, pilihan olahraga, dan target harian. Target ini langsung dipakai di beranda.
- **Beranda**: lintasan harian (gerak, latihan, tidur), hari beruntun, jadwal berikutnya, jantung, tidur, air, dan makan.
- **Latihan**: pilih olahraga dan target, lalu jalankan sesi. Sesi yang selesai masuk ke riwayat dan semua totalnya.
- **Aktivitas**: kalender bulan ini, saringan per olahraga, dan detail tiap sesi.
- **Analitik**: 7 hari, 4 minggu, dan 12 bulan. Semua grafik bisa diketuk, grafik garis juga bisa digeser.
- **Kesehatan**: tidur, jantung, makan dan minum, berat badan.
- **Kemajuan**: program 10K, tantangan bulanan, dan lencana.
- **Mode gelap** dari halaman profil.

## Menjalankan

Butuh Flutter 3.50 atau lebih baru.

```
flutter pub get
flutter run
```

Pengujian dan gambar layar:

```
flutter test
flutter test tool/screenshots_test.dart
```

Video di atas direkam dari aplikasi aslinya, bingkai demi bingkai, lalu dirangkai dengan ffmpeg:

```
flutter test tool/preview_scenes_test.dart
dart run tool/preview.dart
```

## Susunan kode

```
lib/
  data/      model, data contoh, dan laporan analitik
  state/     AppState: semua yang bisa diubah pengguna, disimpan di memori
  theme/     warna, huruf, ikon, gerak, dan format angka
  charts/    lintasan dan semua grafik
  widgets/   tombol, kartu, baris, dan kerangka halaman
  screens/   satu berkas per halaman
```

Beberapa keputusan:

- **Grafik digambar sendiri** dengan `CustomPainter`, tanpa paket grafik, supaya bentuk dan geraknya sama di semua layar.
- **Satu kurva gerak** (`kEase` di `lib/theme/motion.dart`). Grafik bergerak sekali saat pertama terlihat. Kalau pengguna memilih kurangi gerakan di ponselnya, grafik langsung tampil jadi.
- **Merah punya arti**: tombol utama, hari ini, posisi pengguna, dan jalur latihan. Data lain memakai warna netral atau warna topiknya.
- **Data saling cocok** antar layar. `test/data_test.dart` memeriksanya.
- **Tata letak diuji** di lebar 320 sampai 430, teks sampai dua kali lipat (aplikasi membatasinya di 1,3), layar pendek, tablet, dan mode gelap.

## Lisensi huruf

Saira Condensed dan Hanken Grotesk memakai SIL Open Font License. Teks lisensinya ada di `assets/fonts/`.
