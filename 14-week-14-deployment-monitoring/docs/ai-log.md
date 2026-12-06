# Catatan penggunaan AI — Minggu 14

AI dipakai untuk membantu menyusun rancangan pembungkus telemetry, meninjau
penamaan event, dan memeriksa kembali kelengkapan laporan. Tidak ada log
aplikasi, token, API key, isi catatan, atau data pengguna yang dikirim untuk
analisis.

## Bantuan yang dipakai

- Menyusun struktur `Telemetry` agar inisialisasi Firebase yang gagal tidak
  menjatuhkan aplikasi beta.
- Meninjau daftar parameter event supaya hanya berisi data teknis
  (`source`, `screen_name`) dan tidak membawa judul/isi catatan.
- Menyusun test dengan penyedia event/error palsu untuk memeriksa perilaku
  tanpa dashboard Firebase.
- Meninjau konsistensi README, laporan rilis, dan batasan distribusi.

## Verifikasi yang dilakukan

- `flutter analyze --fatal-infos` dijalankan dan hasilnya tanpa issue.
- `flutter test` dijalankan; seluruh 95 test lulus, termasuk test telemetry dan
  alur pembuatan catatan.
- APK dan AAB release dibangun ulang dari sumber minggu ini, lalu APK dipasang
  pada perangkat `2209116AG`.
- `dumpsys package` dipakai untuk memastikan `versionName=1.3.0` dan
  `versionCode=14` benar-benar terpasang.
- Screenshot kartu monitoring diambil dari perangkat setelah halaman digulir;
  status `NONAKTIF` sesuai kondisi tanpa project Firebase.
- Pencarian pada kode memastikan tidak ada `google-services.json`, keystore,
  token, atau nilai kredensial yang ditambahkan ke repositori.

## Hal yang tidak diklaim

AI tidak dipakai sebagai bukti bahwa dashboard Analytics/Crashlytics sudah
menerima data. Karena project Firebase dan Play Console tidak tersedia, tidak
ada tangkapan dashboard, undangan tester, atau hasil distribusi yang dibuat.
Kesimpulan pada laporan dibatasi pada build, test, pemasangan, dan tampilan
perangkat yang benar-benar diperiksa.
