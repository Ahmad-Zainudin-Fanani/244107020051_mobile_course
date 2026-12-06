# Telemetry dan Privasi — Minggu 14

Dokumen ini mencatat data apa yang dikirim oleh fitur monitoring dan apa yang
sengaja tidak dikirim.

## Data yang dikirim

| Event / laporan | Parameter | Tujuan |
| :--- | :--- | :--- |
| `note_created` | `source`: `quick_add` atau `dialog` | Mengetahui jalur pembuatan catatan yang dipakai. |
| `beta_feedback_sent` | `screen_name`: `settings` | Menandai aksi umpan balik beta dari halaman Pengaturan. |
| Non-fatal `uji_non_fatal_beta` | `reason`: `uji_non_fatal_beta`, `fatal`: `false` | Menguji jalur Crashlytics pada build debug. |
| Error fatal Flutter/platform | Pesan error dan stack trace teknis | Menelusuri crash aplikasi. |

## Data yang tidak dikirim

- Judul atau isi catatan pengguna.
- API key Gemini atau kredensial lain.
- Nama, email, nomor telepon, atau identitas pengguna.
- Lokasi, kontak, berkas pribadi, atau data perangkat yang tidak diperlukan.
- Konfigurasi Firebase berupa pengenal client publik, bukan data telemetry pengguna.

## Pengamanan

- Tidak ada `google-services.json`, keystore, token, atau secret di repositori.
- Opsi Firebase Android tersedia sebagai konfigurasi client publik; `google-services.json`
  tetap lokal dan tidak di-commit.
- `Telemetry` menangkap kegagalan inisialisasi dan pengiriman; aplikasi tetap
  berjalan bila layanan monitoring gagal.
- Tombol **Uji error** hanya tampil pada build debug (`kDebugMode`).
- Log debug tidak mencetak isi catatan atau nilai kredensial.

## Status verifikasi

Firebase SDK berhasil diinisialisasi pada perangkat dengan project
`catatan-saya-ad30a`, yang dibuat khusus untuk aplikasi ini. Properti Google
Analytics sudah tertaut (properti `567531267`, stream `16489757510`) dan
dashboard Realtime menampilkan `beta_feedback_sent` dengan event count 1 pada
6 Des 2026 pukul 19:18. UI menyatakan `AKTIF` untuk Analytics; laporan
Crashlytics belum diverifikasi.
