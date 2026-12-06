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
- Nilai `--dart-define` Firebase (hanya dipakai untuk inisialisasi).

## Pengamanan

- Tidak ada `google-services.json`, keystore, token, atau secret di repositori.
- Opsi Firebase hanya dibaca dari `--dart-define` pada build yang membutuhkannya.
- `Telemetry` menangkap kegagalan inisialisasi dan pengiriman; aplikasi tetap
  berjalan tanpa monitoring.
- Tombol **Uji error** hanya tampil pada build debug (`kDebugMode`).
- Log debug tidak mencetak isi catatan atau nilai kredensial.

## Status verifikasi

Pada lingkungan pengerjaan tidak ada project Firebase, sehingga event dan
laporan error tidak terkirim. Status di perangkat adalah
`Tidak aktif — Firebase belum dikonfigurasi`. Setelah project tersedia dan
`flutterfire configure` dijalankan, event di atas perlu diverifikasi ulang di
dashboard sebelum dianggap aktif.
