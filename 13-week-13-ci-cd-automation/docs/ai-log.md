# Catatan penggunaan AI — Minggu 13

AI dipakai untuk membantu meninjau struktur workflow dan meringkas kemungkinan
penyebab error kompilasi Kotlin. Tidak ada log aplikasi, token, key, data
pengguna, atau kredensial yang dikirim untuk analisis.

Hipotesis tentang konflik incremental cache diperiksa terhadap exception
Kotlin yang menyebut path source pada drive `C:` dan project pada `D:`. Saya
mencoba build dengan Pub cache di `D:`; error masih terjadi. Setelah menambah
`-P kotlin.incremental=false`, APK berhasil dibangun. Kesimpulan didasarkan
pada hasil build, bukan saran AI semata.

Pemeriksaan kedua menemukan class registrant `integration_test` tidak tersedia
pada build release. Penyebabnya dicek pada dependency dan output `flutter
create`, lalu dev dependency yang tidak dibutuhkan dihapus pada salinan
Minggu 13. Audit keterjangkauan juga menemukan repository posts lama tidak
dirujuk oleh alur aplikasi; sisa itu dihapus. APK serta AAB kemudian berhasil
dibangun menggunakan `-P kotlin.incremental=false`.
