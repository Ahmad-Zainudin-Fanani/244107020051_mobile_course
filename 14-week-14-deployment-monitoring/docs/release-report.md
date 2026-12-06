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
| Monitoring | SDK Firebase Analytics/Crashlytics berhasil diinisialisasi; dashboard belum diverifikasi |

## Rangkaian kandidat

Workflow CI menautkan hasil ke commit pemicu dan menjalankan format, analisis,
test, build APK, build AAB, lalu mengunggah dua berkas sebagai artefak selama
7 hari dengan nama `minggu-14-android-builds`. Workflow `ci` hijau pada PR #52
untuk commit `5b62b1f`
([run 47609205287](https://github.com/Ahmad-Zainudin-Fanani/244107020051_mobile_course/actions/runs/47609205287));
artefak tersedia pada run tersebut.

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
4. Kartu menampilkan `SDK SIAP`; ini menandakan SDK terinisialisasi, bukan bukti
   event diterima di dashboard Analytics.
5. Tombol **Uji error** tidak tampil pada build release karena dibatasi
   `kDebugMode`.

Pemasangan privat ini bukan pengganti distribusi track pengujian. Tidak ada
tester yang diundang, tidak ada unggahan AAB, dan tidak ada dashboard yang
diperiksa.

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
  `567531267`, stream `16489757510`), tetapi penerimaan event pada dashboard
  Realtime belum diklaim karena belum diperiksa dari sisi server.
- Status `SDK SIAP` di UI sengaja tidak menyatakan dashboard monitoring aktif.
- Event `note_created` dapat dipicu dari dua jalur (dialog dan quick add) dan
  diuji dengan fake sender. Parameter yang diperiksa hanya `source`.
- Non-fatal `uji_non_fatal_beta` hanya dapat dikirim dari build debug; build
  release menyembunyikan tombolnya.
- Tidak ada `google-services.json`, keystore, atau token di repositori.
  Konfigurasi client publik Firebase ada di `firebase_options.dart` dan resource Android.

## Keputusan

Kandidat lolos pemeriksaan lokal, tetapi belum siap diedarkan.
Properti Google Analytics sudah tertaut; verifikasi penerimaan event pada
dashboard Analytics dan laporan Crashlytics masih harus dilakukan. Signing
release terlindungi dan track pengujian juga belum tersedia. Tidak ada klaim
bahwa dashboard sudah menerima data.

## Tindak lanjut

1. Buka dashboard Realtime Analytics project `catatan-saya-ad30a` dan pastikan
   event `beta_feedback_sent` benar-benar diterima.
2. Verifikasi laporan non-fatal `uji_non_fatal_beta` pada dashboard Crashlytics.
3. Unggah AAB ke track internal atau Firebase App Distribution,
   lalu undang tester terbatas.
4. Jadikan verifikasi dashboard pada langkah 1–2 sebagai syarat sebelum
   mengambil keputusan rilis.
5. Ganti debug signing dengan keystore rilis yang disimpan sebagai secret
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
