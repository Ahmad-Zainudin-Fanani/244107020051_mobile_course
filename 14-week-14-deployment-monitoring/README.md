# Laporan Praktikum Minggu 14: Deployment & Monitoring

**Nama:** Ahmad Zainudin Fanani<br>
**NIM:** 244107020051<br>
**Mata Kuliah:** Pemrograman Mobile<br>
**Basis Proyek:** `week5_offline_notes` — aplikasi Minggu 13<br>
**Tautan Repositori:** [244107020051_mobile_course](https://github.com/Ahmad-Zainudin-Fanani/244107020051_mobile_course)<br>
**Versi kandidat:** `1.3.0+14`<br>
**Workflow:** [`../.github/workflows/ci.yml`](../.github/workflows/ci.yml)

## Tujuan

- Menyiapkan kandidat rilis dengan nomor versi dan build yang dapat ditelusuri.
- Membangun Android App Bundle (AAB) sebagai berkas yang biasanya diunggah ke track pengujian.
- Menyiapkan Firebase Analytics dan Crashlytics untuk sinyal penggunaan dan error.
- Meninjau hasil build serta menentukan tindak lanjut berdasarkan bukti yang benar-benar ada.
- Mendokumentasikan distribusi dan status verifikasi monitoring secara jujur.

## Fitur

- Aplikasi catatan Minggu 13 tetap dapat dijalankan dan diuji sebagai satu aplikasi utuh.
- Kandidat rilis dinaikkan menjadi `1.3.0` dengan build `14` pada `pubspec.yaml`.
- Pembungkus `Telemetry` menginisialisasi Firebase Analytics dan Crashlytics menggunakan konfigurasi Android publik; event Analytics `beta_feedback_sent` terverifikasi diterima di dashboard Realtime, sedangkan laporan Crashlytics belum diverifikasi.
- Halaman Pengaturan memiliki kartu **BETA & MONITORING** yang menampilkan status monitoring dan tombol **Catat event beta**.
- Build debug menampilkan tombol **Uji error** untuk mengirim non-fatal ke Crashlytics; tombol ini tidak muncul pada build release.
- Event Analytics yang dikirim hanya data teknis:
  - `note_created` dengan parameter `source` (`quick_add` atau `dialog`).
  - `beta_feedback_sent` dengan parameter `screen_name` (`settings`).
- CI menjalankan format, analyze, test, build APK, build AAB, dan mengunggah artefak `minggu-14-android-builds` selama 7 hari.

## Stack dan dependensi

| Paket / alat | Alasan |
| :--- | :--- |
| Flutter 3.47.2 / Dart 3.13.2 | Sama dengan versi yang dipakai minggu sebelumnya dan CI. |
| `firebase_core` 5.2.0 | Inisialisasi Firebase memakai konfigurasi client publik pada `firebase_options.dart`. |
| `firebase_analytics` 13.1.0 | Mengirim event penggunaan non-sensitif untuk memantau fitur beta. |
| `firebase_crashlytics` 6.1.0 | Mencatat error fatal/non-fatal agar masalah build beta dapat ditelusuri. |
| `flutter_riverpod` | Mempertahankan pengelolaan state aplikasi catatan. |
| `sqflite`, `sqflite_common_ffi` | Database SQLite aplikasi dan test repository lokal. |
| `flutter_secure_storage` | Penyimpanan API key asisten Gemini yang sudah ada pada basis proyek. |
| `go_router`, `dio`, `http`, `shared_preferences`, `path` | Mempertahankan navigasi, jaringan, preferensi, dan dukungan aplikasi basis. |
| `flutter_test`, `flutter_lints` | Test aplikasi dan aturan analisis. |
| `actions/upload-artifact@v4` | Mengarsipkan APK/AAB tanpa menaruh binary build ke Git. |

Tidak ada `google-services.json`, keystore, atau token yang disimpan di
repositori. Konfigurasi Firebase client Android ada pada `firebase_options.dart`
dan resource Android publik yang diperlukan Analytics; nilai tersebut bukan
rahasia server. `google-services.json` tetap lokal dan di-ignore. Folder Android
disimpan khusus di minggu ini karena CI harus membangun APK dan AAB.

## Cara Menjalankan

Prasyarat: Flutter 3.47.2, Android SDK/JDK yang cocok, dan emulator atau
perangkat untuk `flutter run`. Build CI memakai signing debug bawaan; ini
**bukan** signing untuk distribusi produksi. Build lokal Windows memakai
`-P kotlin.incremental=false` karena cache Kotlin lintas drive pada mesin ini.

```bash
cd 14-week-14-deployment-monitoring
flutter pub get
dart format --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
flutter run -d 5751c2fd0013
flutter build apk --release -P kotlin.incremental=false
flutter build appbundle --release -P kotlin.incremental=false
```

Hasil build lokal berada di
`build/app/outputs/flutter-apk/app-release.apk` dan
`build/app/outputs/bundle/release/app-release.aab`.

### Konfigurasi Firebase

Aplikasi memakai project Firebase `catatan-saya-ad30a` (display name
"Catatan Saya") yang dibuat khusus untuk identitas aplikasi ini
(`com.example.week5_offline_notes`). Project Firebase Week 6
(`campus-notify-cb7d5`) tidak dipakai lagi. Konfigurasi client publik tersedia
di `lib/firebase_options.dart` dan resource Android yang diperlukan Analytics.
`google-services.json` tidak diperlukan untuk build ini dan tetap lokal/di-ignore.
Google Analytics sudah tertaut ke project ini (properti `567531267`, stream
`16489757510`). Event `beta_feedback_sent` terverifikasi diterima di dashboard
Realtime pada 6 Des 2026 pukul 19:18 (event count 1), sehingga status UI menjadi
`AKTIF` untuk Analytics. Laporan Crashlytics belum diverifikasi.

## Hasil

Pemeriksaan lokal terakhir:

| Pemeriksaan | Hasil |
| :--- | :--- |
| `dart format` | Tidak ada perubahan. |
| `flutter analyze --fatal-infos` | Tidak ada issue. |
| `flutter test` | 95 test lulus setelah perubahan status UI dan dokumentasi. |
| Build APK release | Berhasil; dibangun ulang setelah konfigurasi Analytics diperbaiki. |
| Build AAB release | Berhasil; dibangun ulang setelah konfigurasi Analytics diperbaiki. |
| Pemasangan | APK terpasang di perangkat `2209116AG`. |
| Versi terpasang | `versionName=1.3.0`, `versionCode=14`. |

Screenshot berikut berasal dari perangkat dan aplikasi yang benar-benar
dipasang, bukan mockup atau tangkapan dashboard:

| Bukti | Keterangan |
| :--- | :--- |
| ![Aplikasi beta di perangkat](screenshots/01-aplikasi-beta-perangkat.png) | Aplikasi `1.3.0+14` berjalan di `2209116AG` — Android 13 (API 33), serial `5751c2fd0013`. |
| ![Kartu Beta & Monitoring](screenshots/02-pengaturan-monitoring.png) | Kartu **BETA & MONITORING** pada build release; `AKTIF` ditampilkan setelah event `beta_feedback_sent` terverifikasi di dashboard Realtime Analytics. |

Status CI: workflow `ci` hijau pada PR #56 untuk commit `407b952`
([run 47650008017](https://github.com/Ahmad-Zainudin-Fanani/244107020051_mobile_course/actions/runs/47650008017)),
lalu hijau lagi pada PR #57 saat penggabungan ke `main`
([run 47651362762](https://github.com/Ahmad-Zainudin-Fanani/244107020051_mobile_course/actions/runs/47651362762)).
Screenshot lokal tetap bukan pengganti status CI, tetapi keduanya sama-sama
berasal dari pemeriksaan yang benar-benar dijalankan.

## Bagian khusus: kandidat rilis, distribusi, dan monitoring

| Item rilis | Catatan |
| :--- | :--- |
| Versi aplikasi | `1.3.0` |
| Build number | `14` |
| Application ID | `com.example.week5_offline_notes` |
| Artefak | APK dan AAB release berhasil dibangun lokal dan disiapkan sebagai artefak CI. |
| Signing | Debug key bawaan Flutter; belum layak untuk rilis produksi. |
| Distribusi | Tidak diunggah ke Play Console atau Firebase App Distribution. |
| Monitoring | Analytics aktif dan event `beta_feedback_sent` terverifikasi diterima di dashboard Realtime; laporan Crashlytics belum diverifikasi. |
| Secret | Tidak ada token, keystore, atau `google-services.json` di repositori. |

### Distribusi yang benar-benar dilakukan

Play Console dan Firebase App Distribution tidak digunakan, sehingga tidak ada
track pengujian internal yang dibuat dan AAB tidak diunggah. Sebagai pengganti
yang jujur, kandidat rilis dipasang secara privat melalui `adb` pada satu
perangkat uji, lalu dijalankan untuk memeriksa versi, layar utama, dan kartu monitoring.

Alternatif ini mendemonstrasikan bahwa APK release dapat dipasang dan dibuka,
tetapi **tidak** membuktikan:

- undangan tester atau pembatasan audiens pada track internal;
- pemrosesan AAB oleh Play Console;
- penerimaan laporan di dashboard Crashlytics.

Tidak ada tangkapan layar dashboard, tautan distribusi, atau angka event yang
direkayasa. Semua bukti yang ditampilkan berasal dari build dan perangkat nyata.

### Monitoring pada build yang diuji

Firebase App, Crashlytics, dan Analytics berhasil diinisialisasi pada perangkat
setelah resource Android publik ditambahkan. Google Analytics sudah tertaut ke
project `catatan-saya-ad30a` (properti `567531267`, stream `16489757510`).
Event `beta_feedback_sent` dipicu ulang setelah penautan dan diproses SDK
(`FA: Logging telemetry for logEvent from database`). Dashboard Realtime
kemudian diperiksa pada 6 Des 2026 pukul 19:18 dan menampilkan
`beta_feedback_sent` dengan event count 1, sehingga penerimaan server
terverifikasi dan status UI dinaikkan menjadi `AKTIF`. Login OAuth Firebase CLI
untuk scope Analytics ditolak Google dengan `403 restricted_client`, sehingga
penautan dilakukan manual di Firebase Console.
Tombol **Uji error** tidak terlihat pada build release karena dibatasi
`kDebugMode`; penerimaan laporan Crashlytics di dashboard juga belum diverifikasi.

### Data yang tidak dikirim

Event hanya membawa nama teknis dan asal aksi. Judul catatan, isi catatan,
API key Gemini, identitas pengguna, dan data pribadi lain tidak dikirim ke
Analytics/Crashlytics dan tidak ditulis ke log. Detail ada di
[`docs/telemetry-privacy.md`](docs/telemetry-privacy.md).

## Refleksi Pembelajaran

1. Saya membedakan artefak build dari rilis terdistribusi. APK/AAB yang berhasil
   dibangun belum berarti aplikasi sudah diuji oleh pengguna; tanpa unggahan ke
   track pengujian, statusnya tetap kandidat lokal.
2. Saya membuat `Telemetry` sebagai pembungkus agar event teknis non-sensitif
   dapat dikirim tanpa mencampur data catatan. SDK berhasil diinisialisasi pada
   perangkat, tetapi dashboard masih perlu diverifikasi secara terpisah.
3. Saya menguji pengiriman event dengan penyedia palsu (fake sender), sehingga
   nama event dan parameter dapat diperiksa tanpa dashboard. Test juga
   memastikan tidak ada judul atau isi catatan yang ikut terkirim.
4. Saya menemukan bahwa tombol **Uji error** hanya muncul pada build debug.
   Screenshot build release membuktikan perilaku itu, sekaligus menunjukkan
   bahwa pengujian jalur Crashlytics di perangkat release memerlukan skenario
   error nyata atau build debug terpisah.
5. Saya menaikkan build number menjadi `14` dan memeriksa `versionName`/
   `versionCode` lewat `dumpsys`, sehingga berkas yang dipasang dapat
   dihubungkan dengan versi di `pubspec.yaml`.
6. Saya memilih tidak mengarang bukti dashboard atau distribusi. Penautan dan
   verifikasi penerimaan Analytics dilakukan dengan pemeriksaan Realtime nyata,
   sedangkan distribusi Play Console/Firebase App Distribution dicatat sebagai
   tindak lanjut, bukan sebagai hasil yang seolah-olah sudah tercapai.

## Batasan

- Project Firebase tersedia dan SDK berhasil diinisialisasi. Properti Google
  Analytics sudah tertaut dan event `beta_feedback_sent` terverifikasi di
  dashboard Realtime; laporan Crashlytics belum diperiksa.
- Login OAuth Firebase CLI untuk scope Analytics gagal dengan `403 restricted_client`.
- Akun Play Console dan distribusi ke track pengujian internal atau Firebase App
  Distribution belum tersedia; bukti distribusi hanya pemasangan privat melalui `adb`.
- Dashboard Crashlytics belum diverifikasi. Status `AKTIF` pada kartu monitoring
  merujuk pada Analytics, bukan laporan Crashlytics.
- `google-services.json` tidak diperlukan/di-commit; konfigurasi Android client
  publik disediakan melalui resource Android dan `firebase_options.dart`.
- APK/AAB masih memakai debug signing dan tidak boleh diedarkan sebagai
  aplikasi produksi.
- Artefak CI disimpan 7 hari dan bukan rilis GitHub/Play Store.
- Screenshot berasal dari perangkat nyata; tidak ada tangkapan dashboard
  Analytics, Crashlytics, atau Play Console.
