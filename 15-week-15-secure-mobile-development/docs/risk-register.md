# Risk Register — Catatan Saya

Register ini mencatat risiko yang **tersisa setelah hardening**. Setiap risiko
yang diterima harus punya alasan, kontrol kompensasi, dan pemicu peninjauan.
Severity mengikuti likelihood × impact; status `Diterima` berarti keputusan
sadar, bukan kelalaian.

Tanggal review: 6 Desember 2026. Peninjau: pemilik repo (mahasiswa). Versi:
`1.4.0+15`.

## Ringkasan

| ID | Risiko sisa | Severity | Keputusan | Pemilik tindak lanjut |
| :--- | :--- | :--- | :--- | :--- |
| R-01 | Database SQLite catatan tidak dienkripsi | Sedang | Diterima | Pengembang |
| R-02 | Artefak rilis saat ini debug-signed | Tinggi | Diterima sementara | Pengembang/CI |
| R-03 | API key Firebase adalah pengenal publik | Rendah | Diterima | Pengembang |
| R-04 | Tidak ada certificate pinning untuk API Google | Sedang | Diterima | Pengembang |
| R-05 | Telemetri opt-in mengirim data teknis; Analytics menulis pembukuan lokal | Rendah | Diterima | Pengembang |
| R-06 | Dashboard Crashlytics belum diverifikasi | Rendah | Terbuka | Pengembang |
| R-07 | Tidak ada uji perangkat root/MobSF/instrumentasi | Sedang | Diterima | Pengembang |
| R-08 | Sebagian dependensi transitif tertahan versi SDK | Rendah | Diterima | Pengembang |
| R-09 | Tidak ada backend/otorisasi server; key ada di perangkat | Sedang | Diterima | Pengembang |
| R-10 | Belum ada distribusi ke track pengujian | Rendah | Terbuka | Pengembang |
| R-11 | Fallback debug signing di CI berisiko terdistribusi | Sedang | Diterima dengan kontrol | Pengembang |
| R-12 | Uji dinamis hanya pada satu perangkat non-root | Rendah | Diterima | Pengembang |

## Detail dan justifikasi

### R-01 — Database SQLite tidak dienkripsi

- **Sumber:** SEC-004/M9. Catatan disimpan di `notes.db` melalui `sqflite`.
- **Likelihood:** Rendah pada perangkat tidak di-root; **Impact:** Tinggi.
- **Severity:** Sedang.
- **Kontrol kompensasi:** Aplikasi berjalan di sandbox Android; backup dan
  transfer perangkat dimatikan; perangkat modern memakai enkripsi penyimpanan
  berbasis file/FBE; tidak ada data catatan yang dikirim ke jaringan.
- **Keputusan:** Diterima untuk rilis offline ini.
- **Alasan:** SQLCipher menambah dependensi native, biaya migrasi, dan risiko
  korupsi data. Nilai catatan pribadi belum sebanding dengan kompleksitas itu
  pada tahap praktikum.
- **Tindak lanjut:** Evaluasi SQLCipher bila aplikasi menyimpan data akademik
  sensitif, mendukung multi-pengguna, atau masuk distribusi publik.
- **Pemicu review:** Perubahan model data, fitur ekspor, atau integrasi backend.

### R-02 — Artefak rilis debug-signed

- **Sumber:** SEC-003. Tidak ada keystore produksi di lingkungan ini.
- **Likelihood:** Tinggi bila artefak diedarkan; **Impact:** Tinggi.
- **Severity:** Tinggi.
- **Kontrol kompensasi:** Artefak hanya dipakai lokal/CI dan diberi label
  non-distribusi; `key.properties` dan keystore di-ignore; build memakai R8 dan
  obfuscation; tidak ada unggahan ke Play Console/App Distribution.
- **Keputusan:** Diterima sementara sampai keystore tersedia.
- **Alasan:** Keystore produksi tidak boleh dibuat atau disimpan oleh agen di
  repo publik; pembuatan dan penyimpanan adalah keputusan pemilik akun.
- **Tindak lanjut:** Buat keystore rilis, simpan sebagai CI secret, isi
  `android/key.properties` secara lokal, lalu verifikasi sertifikat dengan
  `apksigner`. Ganti fallback debug untuk build distribusi.
- **Pemicu review:** Sebelum unggahan pertama ke Play Console.

### R-03 — API key Firebase publik

- **Sumber:** `lib/firebase_options.dart` dan resource Android.
- **Likelihood:** Sedang (penyalahgunaan kuota); **Impact:** Rendah.
- **Severity:** Rendah.
- **Kontrol kompensasi:** API key Firebase memang dikirim ke client dan bukan
  rahasia server. Telemetri opt-in dan minim data. `google-services.json` tidak
  di-commit; konfigurasi dibaca dari opsi client.
- **Keputusan:** Diterima.
- **Alasan:** Menghapus key akan mematikan telemetri resmi; menyembunyikannya di
  client tidak mungkin secara teknis. Perlindungan yang benar adalah pembatasan
  key dan aturan backend, bukan redaksi string.
- **Tindak lanjut:** Batasi API key di Google Cloud Console (package name +
  SHA-1, API yang diizinkan) dan tinjau kuota. Langkah ini memerlukan akses
  konsol dan belum diverifikasi.
- **Pemicu review:** Perubahan project Firebase atau lonjakan kuota.

### R-04 — Tanpa certificate pinning untuk Gemini

- **Sumber:** SEC-001/M5. Endpoint `generativelanguage.googleapis.com`.
- **Likelihood:** Rendah; **Impact:** Tinggi.
- **Severity:** Sedang.
- **Kontrol kompensasi:** HTTPS wajib, cleartext ditolak, hanya trust anchor
  sistem, `badCertificateCallback` tidak pernah dibuat selalu `true`. Tidak ada
  permintaan ke domain selain Google.
- **Keputusan:** Diterima.
- **Alasan:** Domain dikelola Google dan sertifikatnya dirotasi. Pinning tanpa
  backup pin dan proses rotasi berisiko memutus layanan seluruh pengguna.
- **Tindak lanjut:** Bila diperlukan, pin CA/leaf dengan minimal dua pin dan
  prosedur rotasi; uji jalur gagal pada build uji.
- **Pemicu review:** Munculnya backend sendiri dengan domain yang dikendalikan.

### R-05 — Telemetri opt-in dan pembukuan lokal Analytics

- **Sumber:** SEC-002. Event `note_created`, `beta_feedback_sent`, error fatal;
  pembukuan lokal AppMeasurement di
  `shared_prefs/com.google.android.gms.measurement.prefs.xml`.
- **Likelihood:** Rendah; **Impact:** Rendah.
- **Severity:** Rendah.
- **Kontrol kompensasi:** Default mati; pengguna dapat mencabut; parameter tetap
  (`source`, `screen_name`, jenis error); tidak ada judul/isi catatan, API key,
  email, atau identitas. `FirebaseInitProvider` dilepas dan manifest menetapkan
  `firebase_analytics_collection_enabled=false`,
  `firebase_analytics_collection_deferred=true`,
  `google_analytics_adid_collection_enabled=false`, serta
  `google_analytics_ssaid_collection_enabled=false`, sehingga tidak ada event
  yang dikirim sebelum izin. Logcat perangkat dan pemeriksaan APK hasil merge
  ada di `docs/evidence/logcat-check.txt`.
- **Keputusan:** Diterima bila pengguna memberi izin, termasuk pembukuan lokal
  yang tersisa saat koleksi dimatikan.
- **Alasan:** Telemetri diperlukan untuk memantau crash pada rilis beta dan
  sudah diminimalkan. Data hanya dikirim setelah tindakan eksplisit.
  `app_instance_id`, `first_open_time`, dan timestamp sesi dapat tetap ditulis
  secara lokal oleh SDK saat koleksi dimatikan; data itu berada di sandbox
  aplikasi, tidak ditransmisikan sebelum izin, dan terhapus saat data aplikasi
  dibersihkan.
- **Tindak lanjut:** Dokumentasikan retensi di kebijakan privasi dan sediakan
  jalur penghapusan data bila aplikasi dipublikasikan. Tinjau ulang perilaku
  pembukuan lokal pada pembaruan SDK Firebase.
- **Pemicu review:** Penambahan event/parameter baru atau perubahan default SDK.

### R-06 — Dashboard Crashlytics belum diverifikasi

- **Sumber:** Keterbatasan akses akun Firebase.
- **Likelihood:** Sedang (klaim tidak terbukti); **Impact:** Rendah.
- **Severity:** Rendah.
- **Kontrol kompensasi:** Tidak ada klaim penerimaan Crashlytics. Jalur
  pengiriman diuji dengan fake sender; tombol uji error hanya di build debug.
- **Keputusan:** Terbuka.
- **Alasan:** Verifikasi dashboard memerlukan login pemilik akun yang tidak
  tersedia pada sesi ini.
- **Tindak lanjut:** Kirim non-fatal dari build debug, periksa dashboard, lalu
  perbarui dokumen dengan waktu dan bukti.
- **Pemicu review:** Akses akun tersedia.

### R-07 — Uji dinamis terbatas

- **Sumber:** Hanya satu perangkat non-root; tidak ada MobSF/instrumentasi.
- **Likelihood:** Sedang (temuan tidak terdeteksi); **Impact:** Sedang.
- **Severity:** Sedang.
- **Kontrol kompensasi:** Review statis, test negatif, pemeriksaan manifest APK,
  `run-as` pada build debug, dan logcat.
- **Keputusan:** Diterima.
- **Alasan:** Root/emulator dengan Frida dan MobSF memerlukan waktu serta
  perangkat tambahan; praktikum ini menekankan bukti yang dapat dijalankan.
- **Tindak lanjut:** Jalankan MobSF pada APK sendiri dan uji pada emulator
  root bila tersedia.
- **Pemicu review:** Sebelum rilis publik.

### R-08 — Dependensi transitif tertahan

- **Sumber:** `flutter pub outdated`.
- **Likelihood:** Rendah; **Impact:** Rendah.
- **Severity:** Rendah.
- **Kontrol kompensasi:** Dependensi langsung mutakhir; `pubspec.lock`
  di-commit; pembaruan dilakukan lewat `flutter pub upgrade` dan CI.
- **Keputusan:** Diterima.
- **Alasan:** Versi lebih baru tidak kompatibel dengan constraint SDK/paket
  saat ini; memaksa override berisiko merusak build.
- **Tindak lanjut:** Tinjau setiap bulan dan saat Flutter SDK naik.
- **Pemicu review:** Advisory keamanan pada paket yang tertahan.

### R-09 — Tidak ada backend/otorisasi server

- **Sumber:** Arsitektur aplikasi offline-first.
- **Likelihood:** Sedang; **Impact:** Sedang.
- **Severity:** Sedang.
- **Kontrol kompensasi:** Tidak ada data pengguna yang dikirim ke backend
  sendiri; API key milik pengguna; akses AI dibatasi kuota Google; catatan tetap
  lokal.
- **Keputusan:** Diterima.
- **Alasan:** Menambah backend adalah perubahan produk besar dan di luar
  cakupan minggu ini. Tanpa backend, tidak ada IDOR/otorisasi server untuk
  diuji.
- **Tindak lanjut:** Bila sinkronisasi ditambahkan, wajib ada autentikasi,
  otorisasi per objek, rate limit, dan audit log di server.
- **Pemicu review:** Fitur sinkronisasi/akun pengguna.

### R-10 — Belum ada distribusi ke track pengujian

- **Sumber:** Tidak ada akses Play Console/Firebase App Distribution.
- **Likelihood:** Rendah; **Impact:** Rendah.
- **Severity:** Rendah.
- **Kontrol kompensasi:** Build dan pemasangan privat terdokumentasi; tidak ada
  klaim distribusi.
- **Keputusan:** Terbuka.
- **Alasan:** Memerlukan akun dan kebijakan pemilik; tidak dapat dilakukan agen.
- **Tindak lanjut:** Unggah AAB ke internal testing setelah signing produksi
  selesai, lalu undang tester terbatas.
- **Pemicu review:** Akses konsol tersedia.

### R-11 — Fallback debug signing di CI

- **Sumber:** SEC-003. CI tidak memiliki keystore.
- **Likelihood:** Rendah–Sedang; **Impact:** Tinggi.
- **Severity:** Sedang.
- **Kontrol kompensasi:** Artefak CI dinamai build Minggu 15 dan didokumentasikan
  non-distribusi; `key.properties` di-ignore; tidak ada unggahan otomatis ke
  toko; sertifikat diperiksa dengan `apksigner` pada setiap rilis.
- **Keputusan:** Diterima dengan kontrol.
- **Alasan:** Fallback menjaga CI tetap hijau tanpa membocorkan keystore.
- **Tindak lanjut:** Tambahkan pemeriksaan CI yang gagal bila build distribusi
  memakai sertifikat debug; sediakan keystore sebagai secret.
- **Pemicu review:** Penambahan langkah unggah artefak ke toko.

### R-12 — Uji pada satu perangkat

- **Sumber:** Ketersediaan perangkat.
- **Likelihood:** Rendah; **Impact:** Rendah.
- **Severity:** Rendah.
- **Kontrol kompensasi:** Perangkat fisik Android 13, build debug dan release,
  pemeriksaan logcat serta preferensi.
- **Keputusan:** Diterima.
- **Alasan:** Perangkat uji terbatas; hasil tidak digeneralisasi ke semua vendor.
- **Tindak lanjut:** Uji pada minimal satu perangkat lain dan satu emulator API
  berbeda.
- **Pemicu review:** Sebelum rilis publik.

## Risiko yang tidak lagi terbuka

| Temuan | Alasan ditutup |
| :--- | :--- |
| SEC-001 | Manifest, backup, cleartext, dan network config sudah diperbaiki serta diuji |
| SEC-002 | Consent opt-in default mati dan diuji |
| SEC-004 | Opsi secure storage eksplisit dan diuji |
| SEC-005 | Redaksi error dan test negatif |
| SEC-006 | `FLAG_SECURE` berlapis dan diuji |
| SEC-007 | Dependensi tak terpakai dihapus |
| SEC-008 | API key terbukti tidak berada di `shared_prefs` |

## Prosedur peninjauan

1. Tinjau register setiap akhir minggu atau saat ada perubahan izin, dependensi,
   endpoint, atau model data.
2. Setiap risiko yang diterima harus tetap memiliki kontrol kompensasi; bila
   kontrol hilang, status berubah menjadi terbuka.
3. Risiko terbuka (R-06, R-10) harus diselesaikan sebelum klaim distribusi
   publik.
4. Perubahan keputusan dicatat dengan tanggal dan alasan, bukan menghapus baris
   lama.
