# Threat Model — Catatan Saya

Model ini disusun sebelum hardening dan menjadi dasar pemilihan temuan pada
[security-review.md](security-review.md). Pendekatan yang dipakai adalah empat
pertanyaan codelab: apa yang dilindungi, siapa yang menyalahgunakan, bagaimana
jalur serangannya, dan kontrol apa yang tersedia.

## 1. Aset

| ID | Aset | Lokasi | Sensitivitas | Dampak bila bocor/dirusak |
| :--- | :--- | :--- | :--- | :--- |
| A-01 | Isi dan judul catatan pribadi | SQLite lokal `notes.db`, memori, UI | Konfidensial | Kehilangan privasi, kerugian sosial/pekerjaan |
| A-02 | API key Gemini | Secure storage perangkat | Terbatas | Pemakaian kuota/biaya atas nama pemilik key |
| A-03 | Persetujuan dan preferensi telemetri | `SharedPreferences` | Internal | Pengumpulan data tanpa izin, hilangnya kendali pengguna |
| A-04 | Identitas teknis perangkat pada telemetry | Firebase Analytics/Crashlytics | Internal | Profil teknis tersimpan di pihak ketiga |
| A-05 | Konfigurasi Firebase client | `firebase_options.dart`, resource Android | Publik | Bukan rahasia, tetapi memungkinkan penyalahgunaan kuota bila tanpa pembatasan |
| A-06 | Keystore dan kredensial signing rilis | Di luar repo (`android/key.properties`) | Terbatas | Pemasangan APK palsu bila bocor |
| A-07 | Artefak rilis, simbol debug, dan konfigurasi build | `build/`, CI | Internal | Rekayasa balik, modifikasi, pembacaan stack trace produksi |
| A-08 | Reputasi aplikasi/institusi | Publik | Publik | Laporan kebocoran, ketidakpercayaan pengguna |

## 2. Aktor dan kemampuan

| Aktor | Kemampuan | Contoh tindakan |
| :--- | :--- | :--- |
| Pengguna jahat di perangkat yang sama | Membuka aplikasi, mengganti pengaturan | Memicu pengiriman telemetri, menyalahgunakan key tersimpan |
| Penyerang dengan akses fisik | Memegang perangkat, membuka recents, mencoba screenshot | Membaca notifikasi/recents, menyalin layar asisten |
| Malware atau perangkat root | Membaca sandbox aplikasi, hooking, membaca memori | Mencuri database, key, atau preferensi |
| Penyerang jaringan | Mengontrol Wi-Fi/proxy, sertifikat palsu | Menyadap atau memodifikasi respons AI |
| Pihak ketiga rantai pasok | Paket/pub, SDK Firebase, CI | Menambah izin, mengumpulkan data, memasok kode berbahaya |
| Rekan pengembang/CI | Mengubah kode dan pipeline | Tidak sengaja mencetak secret atau memakai signing uji |
| Pengguna sah | Ingin privasi dan kendali | Mencabut telemetri, menghapus catatan |

## 3. Jalur serangan

1. **Penyimpanan lokal.** Database SQLite dan `SharedPreferences` dapat dibaca
   pada perangkat root atau backup yang tidak dilindungi. API key tidak boleh
   berada di sana.
2. **Log dan pesan error.** Detail error upstream dapat memuat key, URL, atau
   payload. Log debug dan UI error adalah saluran kebocoran.
3. **Screenshot dan recents.** Layar detail catatan/asisten dapat tertangkap
   screenshot, screen recorder, atau thumbnail recents.
4. **Backup dan transfer perangkat.** Backup cloud/ADB dapat menyalin catatan
   dan preferensi ke media lain.
5. **Jaringan.** Cleartext HTTP, trust anchor yang terlalu luas, atau
   `badCertificateCallback` yang selalu `true` membuka MITM.
6. **Telemetri.** Inisialisasi SDK tanpa persetujuan mengirim data teknis dan
   dapat memuat informasi yang tidak dijelaskan ke pengguna. Plugin Analytics
   juga memanggil `FirebaseAnalytics.getInstance()` saat engine terpasang, jadi
   kontrol harus mencakup manifest, bukan hanya kode Dart.
7. **Artefak rilis.** Build tanpa obfuscation/R8 mudah dibaca; signing dengan
   debug key memungkinkan pembaruan palsu bila artefak diedarkan.
8. **Rantai pasok.** Dependensi tidak terpakai atau usang menambah permukaan
   serangan dan kewajiban pemeliharaan.
9. **Konfigurasi platform.** Izin advertensi yang tidak diperlukan, komponen
   exported, dan debug aktif memperluas akses.

## 4. Kontrol yang tersedia

| Kontrol | Status awal | Status akhir |
| :--- | :--- | :--- |
| Secure storage (Keystore/Keychain) | Dipakai, opsi implisit | Opsi eksplisit + abstraksi teruji |
| Minimisasi data telemetri | Sebagian (parameter teknis) | Opt-in, default mati, parameter tetap minimal |
| Auto-init Analytics native | Aktif sebelum consent | `FirebaseInitProvider` dilepas; koleksi dimatikan/ditunda dan AD-ID/SSAID mati di manifest |
| Redaksi log/error | Tidak ada | `SensitiveData.redact` pada error upstream |
| `FLAG_SECURE` | Tidak ada | Detail catatan dan asisten |
| Backup aman | Default platform | Dimatikan + aturan ekstraksi |
| Network security config | Tidak ada | Cleartext ditolak, trust anchor sistem |
| Obfuscation/R8 | Tidak ada | Obfuscation + split symbols + R8 |
| Signing rilis | Selalu debug | `key.properties` opsional, fallback didokumentasikan |
| Higiene repo | `.gitignore` dasar | `key.properties`, `*.jks`, `*.keystore` di-ignore |
| Review dependensi | Manual | `pub outdated` + penghapusan dependensi tak terpakai |

## 5. Risiko awal (sebelum hardening)

Skala: likelihood dan impact `Rendah / Sedang / Tinggi`. Tingkat risiko
mengikuti kombinasi keduanya; risiko Tinggi×Tinggi diprioritaskan.

| ID | Aset | Ancaman | Likelihood | Impact | Risiko awal |
| :--- | :--- | :--- | :--- | :--- | :--- |
| T-01 | A-01 | Backup cloud/ADB menyalin database dan preferensi | Sedang | Tinggi | **Tinggi** |
| T-02 | A-02 | Key dibaca dari penyimpanan atau pesan error | Sedang | Tinggi | **Tinggi** |
| T-03 | A-01, A-02 | Screenshot/recents menampilkan catatan dan percakapan | Sedang | Sedang | **Sedang** |
| T-04 | A-04 | Telemetri aktif tanpa persetujuan | Tinggi | Sedang | **Tinggi** |
| T-05 | A-07 | APK release mudah dianalisis/dimodifikasi | Sedang | Sedang | **Sedang** |
| T-06 | A-06 | Artefak debug key diedarkan sebagai rilis | Rendah | Tinggi | **Sedang** |
| T-07 | A-02 | MITM memakai CA tidak tepercaya | Rendah | Tinggi | **Sedang** |
| T-08 | A-01, A-02 | Malware pada perangkat root membaca sandbox | Sedang | Tinggi | **Tinggi** |
| T-09 | A-08 | Izin advertensi memicu pelacakan dan keluhan privasi | Sedang | Sedang | **Sedang** |
| T-10 | A-07 | Dependensi usang/tak terpakai membawa kerentanan | Sedang | Sedang | **Sedang** |

## 6. Pemetaan OWASP Mobile Top 10 (2024)

| Kategori | Relevansi pada aplikasi | Rujukan |
| :--- | :--- | :--- |
| M1 Improper Credential Usage | API key Gemini disimpan di perangkat dan dipakai langsung | SEC-004 |
| M2 Inadequate Supply Chain Security | Dependensi langsung tak terpakai, versi transitif tertahan | SEC-007 |
| M3 Insecure Authentication/Authorization | Tidak ada autentikasi/backend; otorisasi server tidak berlaku | Risiko diterima R-09 |
| M4 Insufficient Input/Output Validation | Input catatan divalidasi lokal; respons AI diperlakukan sebagai teks | SEC-005 |
| M5 Insecure Communication | Tidak ada network security config eksplisit | SEC-001 |
| M6 Inadequate Privacy Controls | Telemetri/auto-init native tanpa consent, error memuat detail | SEC-002, SEC-005 |
| M7 Insufficient Binary Protections | Tanpa obfuscation/R8, signing debug | SEC-003 |
| M8 Security Misconfiguration | Backup, izin advertensi, debug build | SEC-001, SEC-008 |
| M9 Insecure Data Storage | Catatan di SQLite biasa; API key harus aman | SEC-004, R-01 |
| M10 Insufficient Cryptography | Opsi cipher secure storage tidak eksplisit | SEC-004 |

## 7. Asumsi dan batas model

- Perangkat uji tidak di-root. Serangan malware dengan akses root berada di
  luar kendali aplikasi dan dicatat sebagai risiko sisa.
- Tidak ada backend milik sendiri; seluruh otorisasi AI bergantung pada API key
  pengguna dan kebijakan Google.
- Firebase adalah pihak ketiga tepercaya untuk telemetri yang telah diizinkan.
- SDK Analytics native dapat menulis pembukuan lokal (`app_instance_id`,
  `first_open_time`, timestamp sesi) saat koleksi dimatikan, tetapi tidak
  mengirim event sebelum izin; data lokal dibersihkan bersama data aplikasi.
  Sisa ini dicatat sebagai R-05.
- Penyerang tidak memiliki akses ke akun Firebase/Google pemilik aplikasi.
- Threat model ini ditinjau ulang setiap ada fitur, izin, atau dependensi baru.
