# Security Review — Catatan Saya

Review dilakukan pada aplikasi Minggu 14 (`1.3.0+14`) lalu diterapkan pada
versi Minggu 15 (`1.4.0+15`). Setiap temuan menyertakan bukti, dampak,
kemungkinan, tingkat keparahan, mitigasi, dan status. Istilah severity mengikuti
kombinasi likelihood × impact, bukan hanya kategori OWASP.

## 1. Metode

| Tahap | Tindakan | Alat/bukti |
| :--- | :--- | :--- |
| Inventaris | Mendata layar, penyimpanan, endpoint, izin, dan dependensi | `grep` kode, `pubspec.yaml`, manifest |
| Review statis | Membaca kode penyimpanan, error handling, telemetri, manifest, Gradle | Source, `flutter analyze --fatal-infos` |
| Review dependensi | Memeriksa paket langsung/transitif dan yang tidak terpakai | `flutter pub outdated`, `flutter pub deps --style=compact` |
| Build | Membangun APK/AAB rilis dengan obfuscation dan simbol terpisah | `flutter build ...`, `docs/evidence/release-build.txt` |
| Pemeriksaan artefak | Membaca manifest APK dan sertifikat penandatangan | `aapt2 dump xmltree`, `apksigner verify --print-certs` |
| Uji dinamis | Build debug milik sendiri, periksa `shared_prefs` dan logcat | `adb shell run-as`, `adb logcat`, `docs/evidence/device-storage.txt` |
| Regresi | Menjalankan format, analisis, dan seluruh test | `dart format`, `flutter analyze`, `flutter test` |

Tidak ada pengujian terhadap aplikasi milik orang lain. Perangkat uji adalah
perangkat fisik `2209116AG` (Android 13/API 33, serial `5751c2fd0013`) yang
dikendalikan sendiri. Build release tidak debuggable, sehingga inspeksi
`run-as` hanya dilakukan pada build debug dan hasilnya tidak diklaim berlaku
untuk build release.

## 2. Ringkasan temuan

| ID | Temuan | OWASP | Severity | Status |
| :--- | :--- | :--- | :--- | :--- |
| SEC-001 | Izin advertensi, backup, dan konfigurasi jaringan tidak dikunci | M5, M8 | Tinggi | Diperbaiki |
| SEC-002 | Telemetri aktif tanpa persetujuan pengguna | M6 | Tinggi | Diperbaiki |
| SEC-003 | Artefak rilis tanpa obfuscation/R8 dan selalu debug signing | M7 | Tinggi | Diperbaiki sebagian (signing produksi menjadi risiko sisa) |
| SEC-004 | Opsi secure storage implisit dan tidak diuji | M9, M10 | Sedang | Diperbaiki |
| SEC-005 | Detail error upstream dapat membocorkan API key | M4, M6 | Sedang | Diperbaiki |
| SEC-006 | Layar catatan/asisten tidak dilindungi dari screenshot | M6 | Sedang | Diperbaiki |
| SEC-007 | Dependensi langsung tidak terpakai menambah permukaan serangan | M2 | Rendah | Diperbaiki |
| SEC-008 | Preferensi debug dapat dibaca via `run-as` | M8, M9 | Informasional | Diverifikasi/ditutup |

## 3. Detail temuan

### SEC-001 — Konfigurasi Android membuka backup dan izin advertensi

- **Kategori:** M5 Insecure Communication, M8 Security Misconfiguration.
- **Lokasi:** `android/app/src/main/AndroidManifest.xml`,
  `android/app/src/main/res/xml/`.
- **Bukti sebelum:** `docs/evidence/before-manifest.txt` menunjukkan
  `com.google.android.gms.permission.AD_ID`,
  `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`, dan
  `android.permission.ACCESS_ADSERVICES_AD_ID` ter-merge ke APK. Tidak ada
  atribut `allowBackup`, `usesCleartextTraffic`, maupun
  `networkSecurityConfig` pada elemen `<application>`.
- **Dampak:** Data catatan dan preferensi dapat ikut backup cloud/transfer
  perangkat. Izin advertensi memberi sinyal pelacakan yang tidak diperlukan
  aplikasi. Tanpa network security config, kebijakan TLS bergantung pada
  default platform dan tidak dapat diaudit.
- **Kemungkinan:** Sedang. **Severity:** Tinggi.
- **Mitigasi:**
  - Menghapus tiga izin advertensi dengan `tools:node="remove"`.
  - `android:allowBackup="false"`, `android:fullBackupContent="false"`.
  - `android:dataExtractionRules="@xml/data_extraction_rules"` yang
    mengecualikan seluruh domain dari cloud backup dan device transfer.
  - `android:usesCleartextTraffic="false"` dan
    `android:networkSecurityConfig="@xml/network_security_config"` dengan
    `cleartextTrafficPermitted="false"` serta hanya `<certificates src="system" />`.
- **Verifikasi:** `test/security_config_test.dart` mengunci ketiga izin,
  atribut backup, cleartext, dan trust anchor. APK rilis diperiksa ulang dengan
  `aapt2` pada `docs/evidence/after-manifest.txt`; ketiga izin advertensi tidak
  lagi muncul.
- **Status:** Diperbaiki.

### SEC-002 — Telemetri berjalan tanpa persetujuan

- **Kategori:** M6 Inadequate Privacy Controls.
- **Lokasi:** `lib/main.dart`, `lib/core/telemetry.dart`,
  `lib/pages/widgets/telemetry_section.dart`, `lib/data/prefs.dart`,
  `android/app/src/main/AndroidManifest.xml`.
- **Bukti sebelum:** Baseline memanggil `await Telemetry.initialize()` tanpa
  parameter consent. `_start()` langsung menginisialisasi Firebase,
  mengaktifkan collection Analytics/Crashlytics, dan memasang error handler.
  Tidak ada sakelar izin di Pengaturan. Manifest hasil merge juga memuat
  `FirebaseInitProvider` dan tidak menetapkan status koleksi Analytics, sehingga
  SDK native aktif dengan default platform.
- **Dampak:** Data teknis dan laporan error dapat terkirim sebelum pengguna
  memahami atau menyetujuinya. Ini bertentangan dengan prinsip tujuan terbatas
  dan persetujuan.
- **Kemungkinan:** Tinggi. **Severity:** Tinggi.
- **Mitigasi:**
  - `PrefsRepository.getTelemetryConsent()` default `false`.
  - `Telemetry.initialize({bool consent = false})` tidak menyentuh Firebase bila
    consent `false`; `setConsent(true)` baru menginisialisasi Firebase.
  - `setConsent(false)` mematikan collection dan menghentikan pengiriman. Error
    handler hanya mengirim bila `_active && _consent`; pemasangan handler dijaga
    `_handlersInstalled` agar tidak berlapis.
  - `FirebaseInitProvider` dilepas dari manifest dengan `tools:node="remove"`.
  - Setelah provider dilepas, perangkat masih menunjukkan AppMeasurement aktif.
    Penyebabnya: `FlutterFirebaseAnalyticsPlugin.initInstance()` memanggil
    `FirebaseAnalytics.getInstance(context)` saat engine terpasang, sebelum kode
    Dart berjalan. Karena itu manifest menetapkan
    `firebase_analytics_collection_enabled=false`,
    `firebase_analytics_collection_deferred=true`,
    `google_analytics_adid_collection_enabled=false`, dan
    `google_analytics_ssaid_collection_enabled=false`. Telemetry baru
    mengaktifkan koleksi setelah izin diberikan.
  - UI `TelemetrySection` memakai `SwitchListTile` opt-in dan menonaktifkan
    tombol kirim saat izin mati.
- **Verifikasi:** `test/telemetry_test.dart` (no-op tanpa Firebase, pencabutan
  izin menghentikan pengiriman), `test/telemetry_section_test.dart` (default
  menolak dan tombol nonaktif), `test/security_config_test.dart` (provider
  dilepas dan empat metadata Analytics bernilai benar), dan
  `test/widget_test.dart` untuk regresi alur utama. Pemeriksaan APK debug hasil
  merge menunjukkan `provider_matches=0` dan metadata yang benar. Logcat
  perangkat pada `docs/evidence/logcat-check.txt` menunjukkan
  `App measurement disabled via the manifest`,
  `App measurement setting deferred collection: true`, dan
  `Event not sent since app measurement is disabled`; tidak ada
  `FirebaseInitProvider`, tidak ada `FirebaseApp initialization successful`, dan
  tidak ada nilai API key pada log.
- **Risiko sisa:** Dengan koleksi dimatikan, AppMeasurement masih dapat menulis
  pembukuan lokal di `shared_prefs/com.google.android.gms.measurement.prefs.xml`
  (`app_instance_id`, `first_open_time`, timestamp sesi). Data ini berada di
  sandbox aplikasi dan tidak dikirim sebelum izin; dicatat sebagai R-05.
- **Status:** Diperbaiki.

### SEC-003 — Artefak rilis tanpa proteksi biner dan signing uji

- **Kategori:** M7 Insufficient Binary Protections.
- **Lokasi:** `android/app/build.gradle.kts`, `android/app/proguard-rules.pro`,
  proses build rilis.
- **Bukti sebelum:** Baseline hanya menetapkan
  `signingConfig = signingConfigs.getByName("debug")`; tidak ada
  `isMinifyEnabled`, `isShrinkResources`, aturan ProGuard, maupun
  `--obfuscate`/`--split-debug-info`. `docs/evidence/before-signing.txt`
  menunjukkan sertifikat `CN=Android Debug`.
- **Dampak:** Kode Dart dan Java/Kotlin lebih mudah dibaca/dimodifikasi; artefak
  bertanda tangan debug tidak layak didistribusikan dan dapat digantikan APK
  lain bila kunci debug bocor.
- **Kemungkinan:** Sedang. **Severity:** Tinggi.
- **Mitigasi:**
  - Release memakai `isDebuggable = false`, `isMinifyEnabled = true`,
    `isShrinkResources = true`, dan `proguard-rules.pro`.
  - Build rilis dijalankan dengan `--obfuscate
    --split-debug-info=build/symbols`; folder simbol disimpan sebagai artefak CI.
  - Signing rilis dibaca dari `android/key.properties` bila ada; jika tidak,
    debug signing dipakai sebagai fallback lokal/CI dan didokumentasikan sebagai
    non-distribusi.
  - `android/key.properties`, `*.jks`, dan `*.keystore` masuk `.gitignore`.
- **Verifikasi:** `docs/evidence/release-build.txt` mencatat perintah build,
  ukuran artefak, dan keberadaan simbol. `docs/evidence/after-signing.txt`
  mencatat sertifikat artefak saat ini. `test/security_config_test.dart`
  mengunci konfigurasi minify/shrink/non-debuggable dan pembacaan
  `key.properties`.
- **Status:** Diperbaiki sebagian. Keystore produksi tidak tersedia, sehingga
  artefak saat ini tetap debug-signed; hal ini dicatat sebagai R-02 pada
  [risk-register.md](risk-register.md).

### SEC-004 — Opsi secure storage implisit dan tidak teruji

- **Kategori:** M9 Insecure Data Storage, M10 Insufficient Cryptography.
- **Lokasi:** `lib/features/assistant/data/api_key_store.dart`,
  `test/api_key_store_test.dart`.
- **Bukti sebelum:** Baseline memakai `const FlutterSecureStorage()` tanpa opsi
  platform. Tidak ada test yang mengunci algoritma cipher, namespace, atau
  accessibility iOS; akses platform tidak dapat diganti dengan fake.
- **Dampak:** Perilaku penyimpanan bergantung pada default paket yang dapat
  berubah antarversi. Pada iOS, akses Keychain tidak dibatasi ke perangkat ini.
  Regresi konfigurasi tidak terdeteksi.
- **Kemungkinan:** Rendah–Sedang. **Severity:** Sedang.
- **Mitigasi:**
  - `AndroidOptions` eksplisit: `AES_GCM_NoPadding`,
    `RSA_ECB_OAEPwithSHA_256andMGF1Padding`, namespace
    `com.example.week5_offline_notes.secure`.
  - `IOSOptions` eksplisit: `first_unlock_this_device`, `synchronizable=false`.
  - Abstraksi `SecureStorage` + `FlutterSecureStorageAdapter`; key di-trim dan
    nilai kosong menghapus entri.
- **Verifikasi:** `test/api_key_store_test.dart` memeriksa trim, nilai kosong,
  penghapusan, dan peta opsi Android. Pemeriksaan perangkat
  `docs/evidence/device-storage.txt` menunjukkan API key uji tidak berada di
  `shared_prefs`.
- **Status:** Diperbaiki.

### SEC-005 — Pesan error upstream dapat memuat data sensitif

- **Kategori:** M4 Insufficient Input/Output Validation, M6 Privacy.
- **Lokasi:** `lib/features/assistant/data/gemini_assistant.dart`,
  `lib/core/sensitive_data.dart`.
- **Bukti sebelum:** `_extractErrorMessage` mengambil `error.message` dari
  respons HTTP dan `AssistantException` menampilkan `$message` dari event SSE.
  Tidak ada redaksi; pesan pihak ketiga dapat memantulkan key atau detail
  internal ke UI/log.
- **Dampak:** API key atau data percakapan dapat terlihat pada layar, screenshot,
  atau log jika penyedia mengembalikannya dalam pesan error.
- **Kemungkinan:** Sedang. **Severity:** Sedang.
- **Mitigasi:** `SensitiveData.redact` menyamarkan Google API key, bearer token,
  pasangan `api_key`/`token`/`secret`/`password`, dan email. Redaksi diterapkan
  pada detail HTTP 400 dan pesan error SSE sebelum menjadi `AssistantException`.
- **Verifikasi:** `test/sensitive_data_test.dart` (empat pola + teks normal),
  `test/gemini_stream_test.dart` (“detail error HTTP 400 tidak membocorkan API
  key” dan “event error di stream juga diredaksi”).
- **Status:** Diperbaiki.

### SEC-006 — Layar sensitif dapat ditangkap screenshot

- **Kategori:** M6 Inadequate Privacy Controls.
- **Lokasi:** `lib/router.dart`, `lib/core/secure_screen.dart`,
  `lib/core/screen_security.dart`,
  `android/app/src/main/kotlin/com/example/week5_offline_notes/MainActivity.kt`.
- **Bukti sebelum:** Tidak ada penggunaan `FLAG_SECURE`; layar detail catatan
  dan asisten dapat masuk screenshot, screen recorder, dan thumbnail recents.
- **Dampak:** Catatan pribadi dan percakapan AI terlihat oleh orang yang
  memegang perangkat atau aplikasi perekam layar.
- **Kemungkinan:** Sedang. **Severity:** Sedang.
- **Mitigasi:** `SecureScreen` memasang `FLAG_SECURE` melalui MethodChannel
  `com.example.week5_offline_notes/security`. Penghitung referensi memastikan
  flag hanya dilepas setelah layar sensitif terakhir ditutup. Kegagalan kanal
  tidak menjatuhkan aplikasi.
- **Verifikasi:** `test/screen_security_test.dart` menguji referensi ganda,
  pelepasan terakhir, dan kegagalan platform. Pada perangkat uji,
  `dumpsys window windows` menunjukkan flag `SECURE` aktif saat layar asisten
  tampil; `adb shell screencap` keluar dengan kode 1 dan menghasilkan berkas
  0 byte (`docs/evidence/device-secure-flag.txt`). Karena sistem menolak
  tangkapan layar, tidak ada gambar layar sensitif yang disertakan; gambar hitam
  buatan tidak ditambahkan.
- **Status:** Diperbaiki.

### SEC-007 — Dependensi langsung tidak terpakai

- **Kategori:** M2 Inadequate Supply Chain Security.
- **Lokasi:** `pubspec.yaml`.
- **Bukti sebelum:** `dio` tercantum sebagai dependensi langsung, tetapi
  `git grep` tidak menemukan `package:dio` di `lib/`. `cupertino_icons` juga
  tidak dipanggil langsung, tetapi ternyata font-nya dibutuhkan secara
  transitif oleh `cupertino_ui` (dependensi `go_router`); menghapusnya membuat
  build memperingatkan font yang hilang.
- **Dampak:** Permukaan serangan, ukuran build, dan kewajiban pembaruan
  bertambah tanpa manfaat. Paket yang tidak dipakai juga dapat menarik
  dependensi transitif tambahan.
- **Kemungkinan:** Rendah. **Severity:** Rendah.
- **Mitigasi:** `dio` dihapus dari dependensi langsung. `cupertino_icons`
  dipertahankan dan dinaikkan ke `^2.0.0` agar sesuai dengan `cupertino_ui`
  serta tetap mutakhir. `sqflite_common_ffi_web` dinaikkan ke `^1.3.1` untuk
  versi SQLite yang lebih baru.
- **Verifikasi:** `flutter pub get` berhasil; `flutter pub outdated` menunjukkan
  seluruh dependensi langsung mutakhir
  (`docs/evidence/dependency-review.txt`).
- **Status:** Diperbaiki.

### SEC-008 — Preferensi dapat dibaca pada build debug

- **Kategori:** M8 Security Misconfiguration, M9 Insecure Data Storage.
- **Lokasi:** `shared_prefs/FlutterSharedPreferences.xml` pada build debug.
- **Bukti:** Perintah `adb shell run-as com.example.week5_offline_notes cat
  shared_prefs/FlutterSharedPreferences.xml` menampilkan preferensi non-sensitif
  (tema, timestamp, consent) dalam teks biasa. Ini normal untuk build debug dan
  tidak dapat dilakukan pada build release karena `run-as` hanya bekerja untuk
  aplikasi debuggable.
- **Dampak:** Bila API key ditulis ke preferensi, nilai itu dapat dibaca pada
  perangkat debug/root. Karena itu API key wajib berada di secure storage.
- **Kemungkinan:** Sedang pada build debug. **Severity:** Informasional.
- **Mitigasi/verifikasi:** API key uji disimpan melalui UI, lalu
  `shared_prefs` diperiksa dan tidak memuat nilai tersebut
  (`docs/evidence/device-storage.txt`). Data uji dihapus setelah pemeriksaan.
- **Status:** Ditutup dengan bukti; bukan celah pada build rilis.

## 4. Verifikasi dan regresi

| Pemeriksaan | Hasil | Bukti |
| :--- | :--- | :--- |
| `dart format --output=none --set-exit-if-changed lib test` | Tidak ada perubahan | `docs/evidence/verification.txt` |
| `flutter analyze --fatal-infos` | Tidak ada issue | `docs/evidence/verification.txt` |
| `flutter test` | 126 test lulus | `docs/evidence/verification.txt` |
| Build APK/AAB rilis + obfuscation | Berhasil, simbol tersimpan | `docs/evidence/release-build.txt` |
| Manifest APK rilis | Tanpa izin advertensi/provider auto-init; Analytics native dimatikan/ditunda; backup/cleartext/config terpasang | `docs/evidence/after-manifest.txt` |
| Sertifikat APK | Debug (belum ada keystore produksi) | `docs/evidence/after-signing.txt` |
| `shared_prefs` perangkat | API key uji tidak ada | `docs/evidence/device-storage.txt` |
| Logcat saat consent default | Tidak ada inisialisasi Firebase, tidak ada API key | `docs/evidence/logcat-check.txt` |
| Pemindaian rahasia | Hanya nama variabel/penanda contoh | `docs/evidence/secret-scan.txt` |
| Dependensi | Tidak ada dependensi langsung usang | `docs/evidence/dependency-review.txt` |

Test keamanan bersifat negatif dan regresi, bukan bukti bahwa perangkat selalu
aman. Unit test tidak dapat membuktikan perilaku Keystore/Keychain sebenarnya;
karena itu inspeksi perangkat tetap dilakukan dan keterbatasannya dicatat.

## 5. Review berbantuan AI

Prompt dan koreksi lengkap ada di [ai-log.md](ai-log.md). Ringkasnya:

- AI mengusulkan certificate pinning untuk Gemini. **Ditolak** karena
  `generativelanguage.googleapis.com` dikelola Google, sertifikatnya dirotasi
  di luar kendali aplikasi, dan pinning tanpa rencana rotasi berisiko
  memutus layanan. Validasi TLS platform + network security config dipertahankan.
- AI menandai API key Firebase di `firebase_options.dart` sebagai secret.
  **Dikoreksi**: itu pengenal client publik, bukan kredensial server. Risiko
  sebenarnya adalah penyalahgunaan kuota; pembatasan API key di konsol menjadi
  tindak lanjut, bukan penghapusan konfigurasi.
- AI menyarankan enkripsi database dengan SQLCipher. **Ditunda** karena
  menambah dependensi native, biaya migrasi, dan belum ada kebutuhan bisnis
  yang sebanding; dicatat sebagai R-01 dengan kontrol sandbox + enkripsi
  perangkat.
- AI menyarankan menyembunyikan API key di balik backend. **Ditolak untuk
  rilis ini** karena aplikasi tidak memiliki backend dan fitur AI bersifat
  opsional; arsitektur backend adalah perubahan produk, bukan hardening minggu
  ini.

## 6. Refleksi

1. **Risiko paling berdampak** adalah kebocoran API key dan isi catatan melalui
   saluran yang sering diabaikan: preferensi, pesan error, log, screenshot, dan
   backup. Dampaknya langsung ke privasi dan biaya pengguna.
2. **Kontrol yang gagal/absen** adalah consent telemetri, redaksi error,
   proteksi layar, dan konfigurasi rilis. Prioritas diberikan pada kontrol yang
   mengurangi dampak tanpa mengubah arsitektur: manifest, consent, redaksi,
   secure storage, dan build.
3. **Hasil AI yang ditolak** adalah pinning domain pihak ketiga, penghapusan
   konfigurasi Firebase publik, dan enkripsi database penuh. Alasannya adalah
   risiko operasional, kesalahpahaman sifat data, dan biaya perubahan yang tidak
   sebanding.
4. **Risiko sisa yang diterima** adalah SQLite tanpa enkripsi, artefak
   debug-signed, API key Firebase publik, dan ketiadaan pinning. Justifikasinya
   ada di [risk-register.md](risk-register.md); risiko ini dipantau dan menjadi
   tindak lanjut, bukan dianggap hilang.
