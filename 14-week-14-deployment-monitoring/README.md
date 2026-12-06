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
- Mendokumentasikan distribusi dan monitoring secara jujur ketika Play Console/Firebase belum tersedia.

## Fitur

- Aplikasi catatan Minggu 13 tetap dapat dijalankan dan diuji sebagai satu aplikasi utuh.
- Kandidat rilis dinaikkan menjadi `1.3.0` dengan build `14` pada `pubspec.yaml`.
- Pembungkus `Telemetry` menyiapkan Firebase Analytics dan Crashlytics, tetapi tetap aman ketika project Firebase belum ada (mode no-op).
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
| `firebase_core` 5.2.0 | Inisialisasi Firebase tanpa `google-services.json` yang committed, memakai opsi dari `--dart-define`. |
| `firebase_analytics` 13.1.0 | Mengirim event penggunaan non-sensitif untuk memantau fitur beta. |
| `firebase_crashlytics` 6.1.0 | Mencatat error fatal/non-fatal agar masalah build beta dapat ditelusuri. |
| `flutter_riverpod` | Mempertahankan pengelolaan state aplikasi catatan. |
| `sqflite`, `sqflite_common_ffi` | Database SQLite aplikasi dan test repository lokal. |
| `flutter_secure_storage` | Penyimpanan API key asisten Gemini yang sudah ada pada basis proyek. |
| `go_router`, `dio`, `http`, `shared_preferences`, `path` | Mempertahankan navigasi, jaringan, preferensi, dan dukungan aplikasi basis. |
| `flutter_test`, `flutter_lints` | Test aplikasi dan aturan analisis. |
| `actions/upload-artifact@v4` | Mengarsipkan APK/AAB tanpa menaruh binary build ke Git. |

Tidak ada `google-services.json`, keystore, token, atau nilai kredensial yang
disimpan di repositori. Opsi Firebase dibaca dari `--dart-define` dan hanya
dipakai saat build lokal dengan project Firebase yang valid. Folder Android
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

### Menghubungkan Firebase (opsional)

Tanpa project Firebase, aplikasi tetap berjalan dan status di kartu
**BETA & MONITORING** menjadi `Tidak aktif — Firebase belum dikonfigurasi`.
Event dan error tidak dikirim, sehingga build beta tidak gagal.

Jika project Firebase tersedia, jalankan `flutterfire configure` untuk
menambahkan konfigurasi Android resmi, lalu bangun dengan opsi berikut
(nilai di bawah hanya contoh; jangan commit nilai asli):

```bash
flutter build appbundle --release \
  --dart-define=FIREBASE_API_KEY=contoh \
  --dart-define=FIREBASE_APP_ID=contoh \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=contoh \
  --dart-define=FIREBASE_PROJECT_ID=contoh \
  --dart-define=FIREBASE_STORAGE_BUCKET=contoh
```

`--dart-define` bukan tempat aman untuk secret jangka panjang karena nilainya
dapat diekstrak dari aplikasi. Untuk rilis nyata, gunakan konfigurasi
`flutterfire configure` dan lindungi berkas/kredensial yang dihasilkan.

## Hasil

Pemeriksaan lokal terakhir:

| Pemeriksaan | Hasil |
| :--- | :--- |
| `dart format` | Tidak ada perubahan. |
| `flutter analyze --fatal-infos` | Tidak ada issue. |
| `flutter test` | 95 test lulus. |
| Build APK release | Berhasil, 57,9 MB (60.717.592 byte). |
| Build AAB release | Berhasil, 57,6 MB (60.441.063 byte). |
| Pemasangan | APK terpasang di perangkat `2209116AG`. |
| Versi terpasang | `versionName=1.3.0`, `versionCode=14`. |

Screenshot berikut berasal dari perangkat dan aplikasi yang benar-benar
dipasang, bukan mockup atau tangkapan dashboard:

| Bukti | Keterangan |
| :--- | :--- |
| ![Aplikasi beta di perangkat](screenshots/01-aplikasi-beta-perangkat.png) | Aplikasi `1.3.0+14` berjalan di `2209116AG` — Android 13 (API 33), serial `5751c2fd0013`. |
| ![Kartu Beta & Monitoring](screenshots/02-pengaturan-monitoring.png) | Kartu **BETA & MONITORING** pada build release; status `NONAKTIF` karena Firebase belum dikonfigurasi. |

Status CI: workflow `ci` hijau pada PR #52 untuk commit `5b62b1f`
([run 47609205287](https://github.com/Ahmad-Zainudin-Fanani/244107020051_mobile_course/actions/runs/47609205287)).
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
| Monitoring | Kode Analytics/Crashlytics siap, tetapi project Firebase belum tersedia. |
| Secret | Tidak ada token, keystore, atau `google-services.json` di repositori. |

### Distribusi yang benar-benar dilakukan

Play Console, Firebase project, `firebase` CLI, `flutterfire` CLI, dan autentikasi
`gcloud` tidak tersedia pada lingkungan pengerjaan. Karena itu tidak ada track
pengujian internal yang dibuat dan AAB tidak diunggah. Sebagai pengganti yang
jujur, kandidat rilis dipasang secara privat melalui `adb` pada satu perangkat
uji, lalu dijalankan untuk memeriksa versi, layar utama, dan kartu monitoring.

Alternatif ini mendemonstrasikan bahwa APK release dapat dipasang dan dibuka,
tetapi **tidak** membuktikan:

- undangan tester atau pembatasan audiens pada track internal;
- pemrosesan AAB oleh Play Console;
- pengiriman event ke dashboard Analytics;
- penerimaan laporan di dashboard Crashlytics.

Tidak ada tangkapan layar dashboard, tautan distribusi, atau angka event yang
direkayasa. Semua bukti yang ditampilkan berasal dari build dan perangkat nyata.

### Monitoring pada build yang diuji

Karena tidak ada project Firebase, `Telemetry.initialize()` menangkap kegagalan
inisialisasi dan mengubah seluruh pengiriman menjadi no-op. Status di perangkat
adalah `Tidak aktif — Firebase belum dikonfigurasi` dan badge `NONAKTIF`.
Tombol **Uji error** tidak terlihat pada build release karena dibatasi
`kDebugMode`; tombol **Catat event beta** tetap terlihat, tetapi pengiriman
mengembalikan `false` dan menampilkan pesan bahwa event belum terkirim.

Saat project Firebase tersedia, langkah berikutnya adalah menjalankan
`flutterfire configure`, menambahkan plugin Gradle Google Services/Crashlytics,
membangun ulang, lalu memverifikasi event `beta_feedback_sent` dan non-fatal
`uji_non_fatal_beta` di dashboard. Langkah itu belum dilakukan dan tidak
diklaim sudah berhasil.

### Data yang tidak dikirim

Event hanya membawa nama teknis dan asal aksi. Judul catatan, isi catatan,
API key Gemini, identitas pengguna, dan data pribadi lain tidak dikirim ke
Analytics/Crashlytics dan tidak ditulis ke log. Detail ada di
[`docs/telemetry-privacy.md`](docs/telemetry-privacy.md).

## Refleksi Pembelajaran

1. Saya membedakan artefak build dari rilis terdistribusi. APK/AAB yang berhasil
   dibangun belum berarti aplikasi sudah diuji oleh pengguna; tanpa unggahan ke
   track pengujian, statusnya tetap kandidat lokal.
2. Saya memilih membuat `Telemetry` sebagai pembungkus dengan fallback no-op
   agar aplikasi beta tidak bergantung pada project Firebase yang belum ada.
   Keputusan ini membuat build tetap dapat diuji, tetapi juga berarti sinyal
   monitoring tidak dapat diverifikasi pada perangkat saat ini.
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
6. Saya memilih tidak mengarang bukti dashboard atau distribusi. Keterbatasan
   Play Console/Firebase dicatat sebagai batasan, bukan sebagai hasil yang
   seolah-olah sudah tercapai.

## Batasan

- Tidak ada project Firebase, akun Play Console, `firebase` CLI, `flutterfire`
  CLI, maupun autentikasi `gcloud` pada lingkungan pengerjaan.
- Distribusi ke track pengujian internal atau Firebase App Distribution belum
  dilakukan; bukti distribusi hanya pemasangan privat melalui `adb`.
- Dashboard Analytics dan Crashlytics belum diverifikasi karena tidak ada
  project tujuan. Status di perangkat adalah `NONAKTIF`.
- Plugin Gradle Google Services/Crashlytics belum ditambahkan. Jalur yang
  disiapkan untuk rilis nyata adalah `flutterfire configure`, bukan commit
  `google-services.json`.
- APK/AAB masih memakai debug signing dan tidak boleh diedarkan sebagai
  aplikasi produksi.
- Artefak CI disimpan 7 hari dan bukan rilis GitHub/Play Store.
- Screenshot berasal dari perangkat nyata; tidak ada tangkapan dashboard
  Analytics, Crashlytics, atau Play Console.
