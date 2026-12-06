# Aturan R8 untuk build release yang di-minify dan di-shrink.
# Flutter dan Firebase sudah membawa consumer rules; aturan di sini menjaga
# kelas yang diakses lewat refleksi/platform channel.

# Flutter engine dan plugin platform.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Firebase/Google Play services memakai refleksi untuk inisialisasi komponen.
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Metadata Kotlin diperlukan oleh beberapa library.
-keep class kotlin.Metadata { *; }

# Pertahankan nama kelas aplikasi yang dipanggil dari AndroidManifest.
-keep class com.example.week5_offline_notes.MainActivity { *; }
