# Laporan Praktikum Minggu 13: CI/CD & Automation

**Nama:** Ahmad Zainudin Fanani<br>
**NIM:** 244107020051<br>
**Mata Kuliah:** Pemrograman Mobile<br>
**Basis Proyek:** `week5_offline_notes` — aplikasi Minggu 12<br>
**Tautan Repositori:** [244107020051_mobile_course](https://github.com/Ahmad-Zainudin-Fanani/244107020051_mobile_course)<br>
**Versi kandidat:** `1.2.0+13`
**Workflow:** [`../.github/workflows/ci.yml`](../.github/workflows/ci.yml)

## Tujuan

- Menjelaskan alur CI/CD dari commit hingga artefak aplikasi.
- Menjalankan format, analisis statis, test, dan build Android secara otomatis.
- Menyimpan APK dan AAB sebagai artefak yang dapat diperiksa.
- Mencatat versi, commit, dan batasan keamanan secret/signing.

## Fitur

- Aplikasi catatan Minggu 12 dipertahankan sebagai aplikasi yang dapat dijalankan sendiri.
- Workflow GitHub Actions memeriksa perubahan di PR/push ke `develop` atau `main`.
- Pipeline Minggu 13 menjalankan `pub get`, format, analyze, test, build release APK, dan build release AAB.
- APK dan AAB diunggah sebagai artefak Actions selama 7 hari.
- Nomor versi kandidat diatur pada `pubspec.yaml` sebagai `1.2.0+13`.

## Stack dan dependensi

| Paket / alat | Alasan |
| :--- | :--- |
| Flutter 3.47.2 / Dart 3.13.2 | Sama dengan versi yang dipakai pada minggu sebelumnya dan CI. |
| `flutter_riverpod` | Mempertahankan pengelolaan state aplikasi catatan. |
| `sqflite`, `sqflite_common_ffi` | Database SQLite aplikasi dan test repository lokal. |
| `flutter_secure_storage` | Penyimpanan API key asisten yang telah ada pada basis proyek. |
| `go_router`, `dio`, `http`, `shared_preferences`, `path` | Mempertahankan navigasi, integrasi jaringan, preferensi, dan dukungan aplikasi basis. |
| `flutter_test`, `flutter_lints` | Test aplikasi dan aturan analisis. |
| `actions/upload-artifact@v4` | Mengarsipkan hasil APK/AAB tanpa menaruh binary build ke Git. |

Tidak ada dependensi Dart baru yang ditambahkan; dependensi diwarisi dari aplikasi Minggu 12. Folder Android disimpan khusus di minggu ini karena pipeline harus membangun APK dan AAB. Android scaffold memakai debug signing bawaan dan tidak berisi keystore.

## Cara Menjalankan

Prasyarat: Flutter 3.47.2, Android SDK/JDK yang cocok, dan emulator atau perangkat untuk `flutter run`. Build CI memakai signing debug bawaan; ini **bukan** signing untuk distribusi produksi. Build lokal Windows memakai `-P kotlin.incremental=false` karena cache Kotlin lintas drive pada mesin ini.

```bash
cd 13-week-13-ci-cd-automation
flutter pub get
dart format --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
flutter run -d 5751c2fd0013
flutter build apk --release -P kotlin.incremental=false
flutter build appbundle --release -P kotlin.incremental=false
```

Hasil build lokal berada di `build/app/outputs/flutter-apk/app-release.apk` dan `build/app/outputs/bundle/release/app-release.aab`. Pada GitHub, unduh artefak `minggu-13-android-builds` dari halaman Actions run yang sesuai dengan commit kandidat.

## Hasil

Workflow mencatat commit pemicu dan hasil tiap langkah; artefak hanya tersedia jika semua pemeriksaan dan build berhasil. Pemeriksaan lokal menghasilkan 85 test lulus, analyze tanpa issue, format tanpa perubahan, serta APK dan AAB berhasil dibangun. Screenshot berikut berasal dari perangkat dan keluaran build lokal yang benar-benar dijalankan:

| Bukti | Keterangan |
| :--- | :--- |
| ![Aplikasi di perangkat](screenshots/01-aplikasi-perangkat-android.png) | Aplikasi berjalan di `2209116AG` — Android 13 (API 33), serial `5751c2fd0013`. |
| ![Build APK dan AAB](screenshots/02-build-apk-aab.png) | Keluaran build release APK dan AAB dari mesin lokal. |

Status CI jarak jauh dan publikasi artefak akan dicatat setelah workflow dijalankan oleh push/PR; screenshot lokal bukan bukti bahwa GitHub Actions sudah hijau.

## Bagian khusus: alur kandidat dan keamanan rilis

Alur yang disiapkan:

```text
commit / pull request
  -> pub get
  -> format -> analyze -> test
  -> build APK + AAB
  -> upload artefak selama 7 hari
  -> tinjau artefak dan commit sumber dari Actions
```

| Item rilis | Catatan |
| :--- | :--- |
| Versi aplikasi | `1.2.0` |
| Build number | `13` |
| Commit sumber | Dicatat oleh metadata GitHub Actions untuk run terkait. |
| Signing | Build menggunakan debug signing dari scaffold Flutter; belum siap untuk Play Store. |
| Distribusi | Workflow hanya mengarsipkan artefak. Tidak mengunggah ke Play Console. |
| Secret | Tidak ada token atau keystore di repository. Signing release perlu secret terlindungi dan workflow rilis terpisah. |

Tidak ada publikasi Play Store otomatis: modul membedakan artefak CI dari rilis yang sudah disetujui dan ditandatangani. `--dart-define` juga tidak dianggap tempat aman untuk secret karena nilainya dapat diekstrak dari aplikasi.

## Refleksi Pembelajaran

1. Saya mempertahankan `flutter analyze` dan `flutter test` sebagai gerbang sebelum build; jika salah satu gagal, unggah artefak tidak dijalankan.
2. Build pertama menemukan masalah path cache Kotlin lintas drive `C:` dan `D:`. Menaruh Pub cache di drive `D:` saja belum cukup; `-P kotlin.incremental=false` menyelesaikan build pada mesin saya.
3. Build berikutnya menemukan registrant `integration_test` masuk ke release meski minggu 13 tidak membutuhkan test integrasi. Saya melepas dev dependency tersebut pada salinan minggu 13, membuang sisa kode posts yang tidak terjangkau, dan membuat ulang registrant; APK dan AAB kemudian berhasil dibangun.
4. Saya tidak mengaktifkan upload ke Play Console karena belum tersedia konfigurasi signing produksi maupun bukti akses Play Console. Artefak build tidak sama dengan rilis siap edar.
5. Nomor build `13` menghubungkan kandidat dengan versi aplikasi, sedangkan hash commit/run CI menghubungkan file build dengan source yang diperiksa. API key Gemini tetap diinput pengguna, bukan ditaruh di CI.

## Batasan

- Signing APK/AAB masih memakai debug key bawaan Flutter dan hanya cocok untuk demonstrasi build; jangan distribusikan sebagai aplikasi produksi.
- Upload artefak berlaku selama 7 hari dan tidak menciptakan rilis GitHub atau Play Store.
- Belum ada workflow khusus tag/release, signing via GitHub Secrets, atau publikasi otomatis karena perlu kredensial serta persetujuan rilis yang belum tersedia.
- Hasil CI GitHub perlu diverifikasi pada run setelah branch ini di-push/PR; laporan lokal tidak menggantikan status CI jarak jauh.
- Screenshot perangkat berasal dari perangkat Android dan build ditampilkan dari log build lokal yang benar-benar dijalankan, bukan screenshot dashboard Actions.
