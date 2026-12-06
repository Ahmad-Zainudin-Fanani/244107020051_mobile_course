# Jurnal Belajar Minggu 13 — CI/CD & Automation

Saya membawa aplikasi Minggu 12 (84 test dan SQLite FFI) ke folder baru agar
workflow bisa memverifikasi aplikasi secara mandiri. Test counter yang dibuat
oleh `flutter create` tidak sesuai alur aplikasi, jadi saya menggantinya dengan
widget test tambah catatan; hasil keseluruhan menjadi 85 test.

Pemeriksaan lokal:

- `flutter pub get` selesai.
- Pemanggilan format pertama mengubah `lib/data/sync.dart`; pemanggilan kedua
  lulus dengan 62 berkas dan 0 perubahan.
- `flutter analyze --fatal-infos` menghasilkan `No issues found!`.
- `flutter test` menghasilkan `All tests passed!` pada 85 test.
- Build release pertama gagal karena Kotlin incremental cache lintas drive
  Windows; memindahkan Pub cache saja tidak cukup. `-P kotlin.incremental=false`
  membuat APK/AAB berhasil dibangun.
- Build juga menemukan registrant `integration_test` dari dev dependency basis
  Minggu 12 pada target release. Dependency itu tidak diperlukan di Minggu 13;
  setelah dilepas dan registrant dibuat ulang, dua build berhasil. Audit
  jangkauan juga menemukan repository posts/cache lama yang tidak diakses dari
  `main.dart`, sehingga dihapus di salinan Minggu 13.
- APK dipasang ke `2209116AG` dan aplikasi Catatan Saya tampil. Screenshot ada
  di folder `13-week-13-ci-cd-automation/screenshots/`.

Workflow GitHub Actions sudah ditulis, tetapi status jarak jauh belum hijau
karena belum ada PR/run CI dari branch ini. APK/AAB masih memakai debug signing;
belum layak dipublikasikan ke Play Console.
