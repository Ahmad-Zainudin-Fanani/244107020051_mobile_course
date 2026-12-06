# Minggu 15 — Secure Mobile Development

Aplikasi **Catatan Saya** (`com.example.week5_offline_notes`) adalah aplikasi
catatan offline-first dengan asisten AI opsional. Minggu ini aplikasi tidak
ditambah fitur baru; aplikasi ditinjau sebagai sistem, diperkeras, diuji ulang,
dan risiko sisanya didokumentasikan.

## Tujuan dan ruang lingkup

Tujuan praktikum:

1. Memetakan aset dan ancaman aplikasi ke OWASP Mobile Top 10 (2024).
2. Menemukan masalah keamanan nyata pada kode dan konfigurasi, bukan sekadar
   menyalin daftar rekomendasi.
3. Melakukan hardening yang dapat diuji pada penyimpanan, log, jaringan,
   privasi, dan artefak rilis.
4. Menyediakan bukti sebelum/sesudah serta verifikasi untuk setiap perbaikan
   berprioritas tinggi.
5. Mencatat risiko yang dipilih untuk diterima beserta alasannya.

Ruang lingkup: folder `15-week-15-secure-mobile-development/`, aplikasi Android
hasil Minggu 14 (`1.3.0+14`) sebagai baseline. Versi Minggu 15 dinaikkan ke
`1.4.0+15` agar artefak dan bukti dapat dilacak. iOS, backend baru, dan
distribusi ke Play Console berada di luar ruang lingkup.

## Ringkasan hasil

| Area | Sebelum (baseline `1.3.0+14`) | Sesudah (`1.4.0+15`) |
| :--- | :--- | :--- |
| Izin advertensi | `AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_AD_ID` ikut ter-merge dari Firebase | Dihapus eksplisit dengan `tools:node="remove"` |
| Backup | `allowBackup` tidak dinyatakan (default aktif) | `allowBackup="false"`, `fullBackupContent="false"`, aturan `dataExtractionRules` |
| Jaringan | Tidak ada network security config | Cleartext ditolak, hanya trust anchor sistem |
| Telemetri | Firebase diinisialisasi dan mengumpulkan data tanpa pilihan pengguna | Opt-in, default nonaktif; auto-init provider dilepas dan koleksi Analytics native dimatikan/ditunda di manifest |
| API key Gemini | Secure storage dengan opsi default, tanpa test opsi | Keystore/Keychain dengan opsi eksplisit, abstraksi yang dapat diuji |
| Pesan error | Detail error upstream diteruskan apa adanya | Diredaksi sebelum ditampilkan/dilog |
| Layar sensitif | Tidak dilindungi | `FLAG_SECURE` pada detail catatan dan asisten |
| Artefak rilis | Tanpa obfuscation/R8, selalu debug signing | Obfuscation + `--split-debug-info`, R8 minify/shrink, signing rilis opsional |
| Dependensi | `dio` tidak dipakai tetapi terpasang; `cupertino_icons` 1.0.9 tertahan | `dio` dihapus; `cupertino_icons` 2.0.0 dipertahankan karena font dibutuhkan `cupertino_ui` |
| Test | 95 test | 126 test, termasuk test keamanan negatif |

Delapan temuan dicatat pada [docs/security-review.md](docs/security-review.md).
Enam di antaranya diperbaiki dengan perubahan kode/konfigurasi nyata, satu
merupakan temuan verifikasi yang ditutup dengan bukti perangkat, dan satu
berupa risiko signing yang hanya dapat diselesaikan sebagian karena keystore
produksi tidak tersedia.

## Deliverable

```
15-week-15-secure-mobile-development/
├── README.md
├── docs/
│   ├── threat-model.md
│   ├── security-review.md
│   ├── risk-register.md
│   ├── ai-log.md
│   └── evidence/
└── screenshots/
```

| Dokumen | Isi |
| :--- | :--- |
| [docs/threat-model.md](docs/threat-model.md) | Aset, aktor, jalur serangan, kontrol, dan risiko awal |
| [docs/security-review.md](docs/security-review.md) | Temuan SEC-001–SEC-008, bukti, dampak, mitigasi, status |
| [docs/risk-register.md](docs/risk-register.md) | Risiko sisa dan keputusan menerima risiko |
| [docs/ai-log.md](docs/ai-log.md) | Prompt review AI, koreksi, dan keputusan akhir |

## Perbaikan utama

1. **Hardening manifest Android.** Izin advertensi dihapus, `FirebaseInitProvider`
   dilepas, backup dan transfer perangkat dimatikan, cleartext ditolak, network
   security config ditambahkan, dan koleksi Analytics native dimatikan/ditunda
   sampai pengguna memberi izin.
2. **Telemetri opt-in dan auto-init diminimalkan.** `Telemetry.initialize(consent:
   ...)` tidak menyentuh Firebase sebelum pengguna memberi izin. Plugin
   `firebase_analytics` tetap memanggil `FirebaseAnalytics.getInstance()` saat
   engine terpasang, sehingga manifest menetapkan
   `firebase_analytics_collection_enabled=false` dan
   `collection_deferred=true` (plus koleksi AD-ID/SSAID mati) agar AppMeasurement
   tidak mengirim event sebelum izin. Pilihan disimpan di preferensi dan dapat
   dicabut.
3. **Secure storage eksplisit.** API key Gemini memakai AES-GCM dengan kunci
   RSA di Android Keystore dan Keychain non-sinkron di iOS. Akses dibungkus
   abstraksi `SecureStorage` agar dapat diuji tanpa platform channel.
4. **Redaksi data sensitif.** API key, bearer token, pasangan kunci rahasia,
   dan email disamarkan pada pesan error upstream.
5. **Proteksi layar.** `FLAG_SECURE` dipasang berlapis dengan penghitung
   referensi pada layar detail catatan dan asisten.
6. **Artefak rilis.** Obfuscation dan pemisahan simbol diterapkan, R8
   mengecilkan kode, dan signing rilis dibaca dari `android/key.properties`
   yang tidak pernah di-commit.
7. **Rantai pasok.** `dio` yang tidak dipakai dihapus, `cupertino_icons`
   diperbarui ke 2.0.0 karena font-nya dibutuhkan `cupertino_ui` (dependensi
   `go_router`), dan konfigurasi SQLite web diperbarui.

## Cara memverifikasi

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
flutter build apk --release --obfuscate --split-debug-info=build/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Bukti hasil perintah di atas, pemeriksaan manifest APK, pemeriksaan tanda
tangan, dan pemeriksaan perangkat tersedia di
[`docs/evidence/`](docs/evidence/). Perintah `run-as` hanya dijalankan pada
build debug milik sendiri; build release tidak debuggable.

## Bukti perangkat dan screenshot

- Perangkat uji: `2209116AG`, Android 13 (API 33), serial `5751c2fd0013`.
- Screenshot di [`screenshots/`](screenshots/) sudah disamarkan; tidak ada API
  key, email, atau isi catatan pribadi yang ditampilkan.
- Layar sensitif memasang `FLAG_SECURE`. Pada perangkat uji, `adb shell screencap`
  ditolak (exit 1, berkas 0 byte) saat layar asisten tampil; karena itu tidak ada
  gambar layar sensitif yang disertakan dan tidak ada tangkapan hitam buatan.
- Bukti perangkat lain: `docs/evidence/logcat-check.txt` (tidak ada
  `FirebaseInitProvider`, tidak ada inisialisasi Firebase, tidak ada event
  sebelum izin), `docs/evidence/device-storage.txt` (API key uji terenkripsi,
  tidak ada teks biasa), dan `docs/evidence/device-secure-flag.txt`
  (`FLAG_SECURE`).

Rincian bukti dan keterbatasannya ada di
[`docs/security-review.md`](docs/security-review.md).

## Batasan yang diakui

- Tidak ada keystore produksi. Artefak rilis pada repo ini ditandatangani
  dengan debug key dan **bukan artefak distribusi**.
- Dashboard Crashlytics tidak dapat diverifikasi tanpa akses akun; tidak ada
  klaim bahwa laporan Crashlytics diterima.
- AAB tidak diunggah ke Play Console atau Firebase App Distribution.
- Database SQLite lokal tidak dienkripsi (risiko diterima, lihat risk register).
- Tidak ada certificate pinning untuk `generativelanguage.googleapis.com`
  karena domain pihak ketiga yang sertifikatnya dirotasi Google.
- Uji dilakukan pada satu perangkat fisik non-root; tidak ada uji perangkat
  root, MobSF, atau instrumentasi dinamis.

## Refleksi singkat

Risiko paling berdampak adalah kebocoran API key dan isi catatan melalui
saluran yang dianggap sepele: preferensi, log, pesan error, screenshot, dan
backup. Perbaikan diprioritaskan pada kontrol yang mengurangi dampak bila
perangkat atau build disalahgunakan, bukan pada menambah fitur. AI dipakai
untuk menghasilkan hipotesis review; setiap temuan diverifikasi ke kode dan
beberapa rekomendasi AI ditolak karena tidak sesuai arsitektur aplikasi.
