# Catatan Penggunaan AI — Minggu 15

AI dipakai sebagai **reviewer awal**, bukan sumber kebenaran. Tidak ada API key,
token, isi catatan, email, URL privat, atau data pengguna yang dikirim. Potongan
kode yang dikirim sudah disamarkan dan hanya mencakup berkas yang relevan.

## Prompt yang dipakai (disamarkan)

```text
Peran: reviewer keamanan aplikasi mobile.
Konteks: aplikasi Flutter offline-first, catatan lokal SQLite, API key Gemini
disimpan di secure storage, telemetri Firebase opt-in, build Android.
Tugas: petakan potongan kode berikut ke OWASP Mobile Top 10 (2024).
Untuk setiap temuan berikan kategori, alasan, dampak, bukti yang perlu
diperiksa, dan langkah verifikasi. Tandai ketidakpastian. Jangan mengarang API
atau perilaku paket.

Potongan 1: SecureApiKeyStore dengan FlutterSecureStorage default.
Potongan 2: pemetaan error HTTP/SSE yang menampilkan pesan upstream.
Potongan 3: AndroidManifest tanpa allowBackup/networkSecurityConfig.
Potongan 4: Telemetry.initialize() tanpa parameter consent.
Potongan 5: build.gradle.kts release dengan signingConfig debug.
```

## Hipotesis AI dan hasil verifikasi

| Hipotesis AI | Verifikasi | Keputusan |
| :--- | :--- | :--- |
| API key disimpan di `SharedPreferences` | Kode memakai `flutter_secure_storage`; bukan prefs | **False positive**; tetap diuji di perangkat |
| Opsi cipher/Keychain tidak eksplisit dan tidak diuji | Benar; baseline memakai default dan tidak ada test opsi | Diterima sebagai SEC-004 |
| Pesan error upstream dapat membocorkan key | Benar; `error.message` diteruskan tanpa redaksi | Diterima sebagai SEC-005 |
| Backup dan cleartext tidak dikunci | Benar; manifest tidak menyatakan atribut tersebut | Diterima sebagai SEC-001 |
| Telemetri berjalan tanpa consent | Benar; `initialize()` langsung menginisialisasi Firebase | Diterima sebagai SEC-002 |
| Release memakai debug signing dan tanpa obfuscation | Benar; terlihat pada Gradle dan sertifikat APK | Diterima sebagai SEC-003 |
| Perlu certificate pinning untuk Gemini | Sebagian benar secara teori, tetapi domain pihak ketiga | **Ditolak**; alasan di bawah |
| API key Firebase harus dihapus dari repo | Salah kategori; itu pengenal client publik | **Dikoreksi** |
| Database wajib SQLCipher | Manfaat ada, tetapi biaya/migrasi tinggi | **Ditunda** sebagai R-01 |
| API key harus dipindah ke backend | Benar untuk produk besar, tetapi mengubah arsitektur | **Ditolak untuk rilis ini**; R-09 |

## Rekomendasi AI yang ditolak dan alasannya

1. **Certificate pinning `generativelanguage.googleapis.com`.**
   Domain dikendalikan Google dan sertifikatnya dirotasi. Pinning tanpa backup
   pin dan prosedur rotasi dapat memutus layanan. Kontrol yang dipakai: HTTPS
   wajib, cleartext ditolak, hanya CA sistem, dan tidak ada callback sertifikat
   yang selalu menerima.
2. **Menghapus API key Firebase dari `firebase_options.dart`.**
   Nilai itu memang dikirim ke client dan bukan rahasia server. Menghapusnya
   mematikan telemetri resmi tanpa menambah keamanan. Perlindungan yang benar
   adalah pembatasan API key di konsol (R-03).
3. **Enkripsi SQLite dengan SQLCipher sekarang.**
   Menambah dependensi native, ukuran aplikasi, migrasi data, dan risiko
   korupsi. Untuk catatan offline tanpa backend, sandbox + enkripsi perangkat +
   backup mati dianggap cukup; dicatat sebagai R-01 dengan pemicu review.
4. **Memindahkan API key Gemini ke backend.**
   Aplikasi tidak memiliki backend dan fitur AI opsional. Ini perubahan produk,
   bukan hardening. Bila sinkronisasi ditambahkan, keputusan ditinjau ulang.

## Koreksi terhadap output AI

- AI menyebut “token di SharedPreferences” tanpa membedakan API key Gemini dan
  preferensi non-sensitif. Verifikasi kode dan perangkat menunjukkan API key
  tidak pernah ditulis ke preferensi.
- AI menyarankan `badCertificateCallback` untuk menerima sertifikat tertentu.
  Rekomendasi itu tidak dipakai karena callback semacam itu mudah salah dan
  dapat mematikan manfaat TLS; aplikasi memakai validasi platform.
- AI menganggap semua temuan berstatus tinggi. Severity dikoreksi berdasarkan
  likelihood × impact dan konteks nyata (mis. cleartext sudah diblokir default
  target SDK modern, sehingga menjadi bagian dari SEC-001, bukan temuan
  terpisah yang kritis).
- Pemeriksaan perangkat menemukan bahwa menghapus `FirebaseInitProvider` saja
  tidak cukup: plugin `firebase_analytics` memanggil
  `FirebaseAnalytics.getInstance()` saat engine terpasang, sebelum kode Dart
  berjalan. Perilaku ini tidak diprediksi dari review statis; mitigasi
  ditambahkan di manifest (`collection_enabled=false`,
  `collection_deferred=true`, AD-ID/SSAID mati) dan diverifikasi ulang lewat
  logcat perangkat.

## Verifikasi yang benar-benar dijalankan

- `dart format --output=none --set-exit-if-changed lib test` — bersih.
- `flutter analyze --fatal-infos` — tanpa issue.
- `flutter test` — 126 test lulus, termasuk test keamanan negatif.
- Build APK/AAB rilis dengan `--obfuscate --split-debug-info=build/symbols`.
- Pemeriksaan manifest dan sertifikat APK dengan `aapt2`/`apksigner`.
- Pemeriksaan `shared_prefs` dan logcat pada build debug di perangkat
  `2209116AG`; data uji dihapus setelahnya.
- `flutter pub outdated` dan `flutter pub deps --style=compact`.

## Hal yang tidak diklaim

AI tidak dipakai sebagai bukti bahwa dashboard Crashlytics menerima data,
bahwa aplikasi aman secara absolut, atau bahwa distribusi sudah dilakukan.
Tidak ada dashboard, hasil distribusi, atau screenshot palsu. Klaim dibatasi
pada artefak dan pemeriksaan yang benar-benar dijalankan; keterbatasan dicatat
di [risk-register.md](risk-register.md).
