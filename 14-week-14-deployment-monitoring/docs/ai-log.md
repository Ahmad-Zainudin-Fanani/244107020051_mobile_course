# Catatan penggunaan AI — Minggu 14

AI dipakai untuk membantu menyusun rancangan pembungkus telemetry, meninjau
penamaan event, dan memeriksa kembali kelengkapan laporan. Tidak ada log
aplikasi, token, API key, isi catatan, atau data pengguna yang dikirim untuk
analisis.

## Bantuan yang dipakai

- Menyusun struktur `Telemetry` agar inisialisasi Firebase yang gagal tidak
  menjatuhkan aplikasi beta.
- Meninjau daftar parameter event supaya hanya berisi data teknis
  (`source`, `screen_name`) dan tidak membawa judul/isi catatan.
- Menyusun test dengan penyedia event/error palsu untuk memeriksa perilaku
  tanpa dashboard Firebase.
- Meninjau konsistensi README, laporan rilis, dan batasan distribusi.

## Verifikasi yang dilakukan

- `flutter analyze --fatal-infos` dijalankan dan hasilnya tanpa issue.
- `flutter test` dijalankan setelah perubahan; seluruh 95 test lulus, termasuk
  test telemetry dan alur pembuatan catatan.
- APK dan AAB release dibangun ulang dari sumber minggu ini, lalu APK dipasang
  pada perangkat `2209116AG`.
- `dumpsys package` dipakai untuk memastikan `versionName=1.3.0` dan
  `versionCode=14` benar-benar terpasang.
- Resource Android publik ditambahkan agar Analytics native mendapat
  `google_app_id`; log perangkat tidak lagi menampilkan `Missing google_app_id`.
- Konfigurasi diarahkan ke project `catatan-saya-ad30a`, project Firebase yang
  dibuat khusus untuk `com.example.week5_offline_notes`; resource Android dan
  `firebase_options.dart` diperbarui ke app ID project tersebut.
- Event `beta_feedback_sent` dipicu ulang setelah penautan Google Analytics dan
  diproses SDK (`FA: Logging telemetry for logEvent from database`). Dashboard
  Realtime kemudian menampilkan event tersebut dengan event count 1 (6 Des 2026,
  19:18), sehingga penerimaan server terverifikasi. Screenshot kartu monitoring
  menampilkan `AKTIF`.
- `google-services.json` tetap di-ignore dan tidak ditambahkan ke repositori;
  konfigurasi client publik terdapat pada `firebase_options.dart` dan resource Android.

## Hal yang tidak diklaim

AI tidak dipakai sebagai bukti bahwa dashboard Analytics/Crashlytics sudah
menerima data. Penerimaan event Analytics diverifikasi lewat pemeriksaan
dashboard Realtime pada 6 Des 2026 pukul 19:18; laporan Crashlytics belum
diperiksa. Play Console/Firebase App Distribution tidak digunakan. Tidak ada
tangkapan
dashboard, undangan tester, atau hasil distribusi yang dibuat. Kesimpulan
dibatasi pada build, test, pemasangan, log perangkat, dan tampilan yang
benar-benar diperiksa.
