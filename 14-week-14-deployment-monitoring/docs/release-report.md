# Catatan Kandidat Rilis Minggu 14

| Item | Hasil |
| :--- | :--- |
| Versi / build | `1.3.0+14` |
| Application ID | `com.example.week5_offline_notes` |
| Build APK | Berhasil lokal setelah perbaikan konfigurasi Android; `build/app/outputs/flutter-apk/app-release.apk` |
| Build AAB | Berhasil lokal setelah perbaikan konfigurasi Android; `build/app/outputs/bundle/release/app-release.aab` |
| Analisis | `flutter analyze --fatal-infos` — tanpa issue |
| Format | `dart format` — tanpa perubahan |
| Test | `flutter test` — 95 test lulus setelah perubahan status UI |
| Perangkat | `2209116AG`, Android 13 (API 33), serial `5751c2fd0013` |
| Versi terpasang | `versionName=1.3.0`, `versionCode=14` |
| Signing | Debug key scaffold Flutter; bukan signing produksi |
| Distribusi | Tidak diunggah ke Play Console atau Firebase App Distribution |
| Monitoring | Analytics terverifikasi aktif di dashboard Realtime; laporan Crashlytics belum diverifikasi |

## Rangkaian kandidat

Workflow CI menautkan hasil ke commit pemicu dan menjalankan format, analisis,
test, build APK, build AAB, lalu mengunggah dua berkas sebagai artefak selama
7 hari dengan nama `minggu-14-android-builds`. Workflow `ci` hijau pada PR #56
untuk commit `407b952`
([run 47650008017](https://github.com/Ahmad-Zainudin-Fanani/244107020051_mobile_course/actions/runs/47650008017))
dan hijau lagi pada PR #57 saat penggabungan ke `main`
([run 47651362762](https://github.com/Ahmad-Zainudin-Fanani/244107020051_mobile_course/actions/runs/47651362762));
artefak tersedia pada kedua run tersebut.

Nomor build `14` dan versi `1.3.0` dinaikkan dari kandidat Minggu 13
(`1.2.0+13`). Pemeriksaan `dumpsys package` pada perangkat uji menunjukkan
nilai yang sama dengan `pubspec.yaml`, sehingga APK yang dipasang dapat
dihubungkan dengan sumber kandidat.

## Bukti pemasangan privat

1. APK release dipasang dengan `adb install -r` pada perangkat `2209116AG`.
2. Aplikasi dibuka dan layar utama diperiksa; hasilnya disimpan sebagai
   `screenshots/01-aplikasi-beta-perangkat.png`.
3. Halaman Pengaturan digulir sampai kartu **BETA & MONITORING** terlihat;
   hasilnya disimpan sebagai `screenshots/02-pengaturan-monitoring.png`.
4. Kartu menampilkan `AKTIF` setelah event `beta_feedback_sent` terverifikasi
   diterima di dashboard Realtime Analytics.
5. Tombol **Uji error** tidak tampil pada build release karena dibatasi
   `kDebugMode`.

Pemasangan privat ini bukan pengganti distribusi track pengujian. Tidak ada
tester yang diundang dan tidak ada unggahan AAB. Dashboard Analytics Realtime
diperiksa secara manual setelah event dikirim, tetapi dashboard Crashlytics
belum diperiksa.

## Temuan

- Build release APK dan AAB berhasil setelah dependensi Firebase ditambahkan.
- Konfigurasi diarahkan ke project Firebase `catatan-saya-ad30a` (display name
  "Catatan Saya") yang dibuat khusus untuk `com.example.week5_offline_notes`.
  Project Week 6 (`campus-notify-cb7d5`) tidak dipakai lagi.
- Firebase App, Analytics, dan Crashlytics berhasil diinisialisasi pada
  perangkat; log tidak lagi menunjukkan `Missing google_app_id` dan `FA`
  melaporkan `App measurement initialized` untuk app ID project baru.
- Tombol event mengonfirmasi panggilan `beta_feedback_sent` diproses SDK dari
  sisi aplikasi. Google Analytics sudah tertaut ke project (properti
  `567531267`, stream `16489757510`) dan dashboard Realtime menampilkan
  `beta_feedback_sent` dengan event count 1 pada 6 Des 2026 pukul 19:18.
- Status UI `AKTIF` merujuk pada penerimaan Analytics yang sudah diverifikasi;
  laporan Crashlytics belum diverifikasi.
- Event `note_created` dapat dipicu dari dua jalur (dialog dan quick add) dan
  diuji dengan fake sender. Parameter yang diperiksa hanya `source`.
- Non-fatal `uji_non_fatal_beta` hanya dapat dikirim dari build debug; build
  release menyembunyikan tombolnya.
- Tidak ada `google-services.json`, keystore, atau token di repositori.
  Konfigurasi client publik Firebase ada di `firebase_options.dart` dan resource Android.

## Keputusan

Kandidat lolos pemeriksaan lokal, tetapi belum siap diedarkan.
Analytics sudah terbukti menerima event; verifikasi laporan Crashlytics masih
harus dilakukan. Signing release terlindungi dan track pengujian juga belum
tersedia. Dashboard Crashlytics tidak diklaim sudah menerima data.

## Tindak lanjut

1. Verifikasi laporan non-fatal `uji_non_fatal_beta` pada dashboard Crashlytics.
2. Unggah AAB ke track internal atau Firebase App Distribution,
   lalu undang tester terbatas.
3. Ganti debug signing dengan keystore rilis yang disimpan sebagai secret
   terproteksi dan tidak pernah masuk repositori.

## Refleksi

1. Build yang berhasil bukan bukti distribusi; tanpa unggahan ke track
   pengujian, kandidat tetap berada di tingkat lokal.
2. Inisialisasi SDK pada perangkat membuktikan jalur client siap; penerimaan
   server-side tetap harus diverifikasi terpisah pada dashboard.
3. Pengujian dengan fake sender memberi bukti yang dapat diperiksa tanpa
   dashboard dan sekaligus memverifikasi minimisasi data.
4. Perbedaan perilaku debug dan release pada tombol uji error harus
   diperhitungkan saat merencanakan pengujian Crashlytics di perangkat.
5. Menyatakan keterbatasan secara terbuka lebih berguna daripada menampilkan
   bukti dashboard yang tidak pernah dijalankan.
