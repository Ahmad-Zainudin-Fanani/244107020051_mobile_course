# Catatan Kandidat Rilis Minggu 13

| Item | Hasil |
| :--- | :--- |
| Versi / build | `1.2.0+13` |
| Build APK | Berhasil lokal, `build/app/outputs/flutter-apk/app-release.apk` (56,9 MB) |
| Build AAB | Berhasil lokal, `build/app/outputs/bundle/release/app-release.aab` (55,7 MB) |
| Analisis | `flutter analyze --fatal-infos` — tanpa issue |
| Test | `flutter test` — 85 test lulus |
| Perangkat | `2209116AG`, Android 13 (API 33), serial `5751c2fd0013` |
| Signing | Debug key scaffold Flutter; bukan signing produksi |
| Distribusi | Belum diunggah ke Play Console |

## Rangkaian kandidat

Workflow menautkan hasil ke commit pemicu dan menjalankan format, analisis,
test, build APK, build AAB, lalu mengunggah dua berkas sebagai artefak selama
7 hari. Artefak CI baru tersedia setelah branch dipush dan Actions dijalankan;
belum ada bukti run GitHub jarak jauh pada catatan ini.

## Masalah build lokal yang ditemukan

Build pertama gagal pada Kotlin incremental compiler karena source project ada
di drive `D:` sedangkan cache Pub berada di drive `C:`. Memindahkan `PUB_CACHE`
ke drive `D:` belum menghilangkan konflik cache incremental. Build berhasil
dengan argumen Gradle `-P kotlin.incremental=false`. Percobaan kedua menemukan
registrant `integration_test` tercantum pada release padahal minggu ini tidak
membutuhkannya. Dependency dev `integration_test` dan sisa kode posts/cache
yang tak terjangkau dari `main.dart` dihapus dari salinan minggu 13. Setelah
registrant dibuat ulang, APK/AAB berhasil dibangun dan APK dipasang di perangkat.

## Keputusan dan tindak lanjut

Kandidat hanya dianggap lolos pemeriksaan lokal. Tahan distribusi umum sampai
CI hijau, signing release memakai keystore yang disimpan sebagai secret
terproteksi, dan uji internal benar-benar dilakukan. Belum ada keputusan
publikasi Play Store.
