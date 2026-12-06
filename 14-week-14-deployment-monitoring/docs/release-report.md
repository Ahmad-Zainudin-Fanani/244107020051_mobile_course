# Catatan Kandidat Rilis Minggu 14

| Item | Hasil |
| :--- | :--- |
| Versi / build | `1.3.0+14` |
| Application ID | `com.example.week5_offline_notes` |
| Build APK | Berhasil lokal, `build/app/outputs/flutter-apk/app-release.apk` (57,9 MB) |
| Build AAB | Berhasil lokal, `build/app/outputs/bundle/release/app-release.aab` (57,6 MB) |
| Analisis | `flutter analyze --fatal-infos` — tanpa issue |
| Format | `dart format` — tanpa perubahan |
| Test | `flutter test` — 95 test lulus |
| Perangkat | `2209116AG`, Android 13 (API 33), serial `5751c2fd0013` |
| Versi terpasang | `versionName=1.3.0`, `versionCode=14` |
| Signing | Debug key scaffold Flutter; bukan signing produksi |
| Distribusi | Tidak diunggah ke Play Console atau Firebase App Distribution |
| Monitoring | Kode siap; status perangkat `Tidak aktif — Firebase belum dikonfigurasi` |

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
4. Kartu menampilkan status `Tidak aktif — Firebase belum dikonfigurasi` dan
   badge `NONAKTIF`, sesuai kondisi lingkungan tanpa project Firebase.
5. Tombol **Uji error** tidak tampil pada build release karena dibatasi
   `kDebugMode`.

Pemasangan privat ini bukan pengganti distribusi track pengujian. Tidak ada
tester yang diundang, tidak ada unggahan AAB, dan tidak ada dashboard yang
diperiksa.

## Temuan

- Build release APK dan AAB berhasil setelah dependensi Firebase ditambahkan.
- Aplikasi tetap berjalan normal tanpa project Firebase. Inisialisasi yang
  gagal ditangkap dan telemetry menjadi no-op, bukan crash saat startup.
- Status monitoring tampil benar di UI dan sesuai dengan kondisi sebenarnya.
- Event `note_created` dapat dipicu dari dua jalur (dialog dan quick add) dan
  diuji dengan fake sender. Parameter yang diperiksa hanya `source`.
- Non-fatal `uji_non_fatal_beta` hanya dapat dikirim dari build debug; build
  release menyembunyikan tombolnya.
- Tidak ada `google-services.json`, keystore, token, atau nilai kredensial di
  repositori.

## Keputusan

Kandidat dianggap lolos pemeriksaan lokal, tetapi belum siap diedarkan.
Distribusi ditahan sampai tersedia project Firebase, konfigurasi Gradle resmi,
signing release yang terlindungi, dan track pengujian yang benar-benar dibuat.
Karena dashboard tidak dapat diakses, tidak ada klaim bahwa Analytics atau
Crashlytics sudah menerima data.

## Tindak lanjut

1. Buat project Firebase dan jalankan `flutterfire configure` pada salinan
   minggu ini.
2. Tambahkan plugin Gradle Google Services/Crashlytics untuk build Android.
3. Bangun ulang AAB, unggah ke track internal atau Firebase App Distribution,
   lalu undang tester terbatas.
4. Verifikasi event `beta_feedback_sent` dan non-fatal `uji_non_fatal_beta` di
   dashboard sebelum mengambil keputusan rilis.
5. Ganti debug signing dengan keystore rilis yang disimpan sebagai secret
   terproteksi dan tidak pernah masuk repositori.

## Refleksi

1. Build yang berhasil bukan bukti distribusi; tanpa unggahan ke track
   pengujian, kandidat tetap berada di tingkat lokal.
2. Fallback no-op membuat aplikasi tetap dapat diuji, tetapi mengurangi nilai
   monitoring sampai project Firebase benar-benar terhubung.
3. Pengujian dengan fake sender memberi bukti yang dapat diperiksa tanpa
   dashboard dan sekaligus memverifikasi minimisasi data.
4. Perbedaan perilaku debug dan release pada tombol uji error harus
   diperhitungkan saat merencanakan pengujian Crashlytics di perangkat.
5. Menyatakan keterbatasan secara terbuka lebih berguna daripada menampilkan
   bukti dashboard yang tidak pernah dijalankan.
