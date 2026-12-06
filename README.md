## Identitas Mahasiswa

| Keterangan | Informasi |
|---|---|
| Nama | Ahmad Zainudin Fanani |
| NIM | 244107020051 |
| Mata Kuliah | Pemrograman Mobile |

---

## Daftar Materi dan Aktivitas Perkuliahan

Portfolio ini berisi rangkuman materi serta tugas yang dikerjakan selama proses pembelajaran Pemrograman Mobile dalam 16 minggu perkuliahan.

| Pertemuan | Materi | Keterangan | Dokumentasi |
|:---:|---|:---:|---|
| 1 | Pengenalan Ekosistem Mobile dan Flutter Refresh | Selesai | [Lihat Materi dan Tugas](./01-week-1-mobile-development-ecosystem-flutter-refresh) |
| 2 | Declarative UI dan Responsive Design | Selesai | [Lihat Materi dan Tugas](./02-week-2-declarative-ui-responsive-design) |
| 3 | Navigation dan State Management | Selesai | [Lihat Materi dan Tugas](./03-week-3-navigation-state-management) |
| 4 | API dan Asynchronous Programming | Selesai | [Lihat Materi dan Tugas](./04-week-4-networking-rest-api) |
| 5 | Local Storage dan Offline-First (SQLite & Shared Preferences) | Selesai | [Lihat Materi dan Tugas](./05-week-5-local-storage-offline-first) |
| 6 | Authentication, Security & FCM | Selesai | [Lihat Materi dan Tugas](./06-week-6-authentication-security-fcm) |
| 7 | Ujian Tengah Semester / UTS Project | Selesai | [Lihat Materi dan Tugas](./07-week-7-clean-architecture) |
| 8 | Mid Project Review & Code Review | Selesai | [Lihat Materi dan Tugas](./08-week-8-mid-project-review) |
| 9 | AI-Assisted Development (Search + Empty State) | Selesai | [Lihat Materi dan Tugas](./09-week-9-ai-assisted-development) |
| 10 | AI Feature Integration (Chat Asisten Gemini + Secure API Key) | Selesai | [Lihat Materi dan Tugas](./10-week-10-ai-feature-integration) |
| 11 | Optimasi Performa (Profiling, Rebuild, dan Query) | Selesai | [Lihat Materi dan Tugas](./11-week-11-performance-optimization) |
| 12 | Pengujian dan Jaminan Kualitas (Unit, Widget, Integration Test) | Selesai | [Lihat Materi dan Tugas](./12-week-12-testing-quality-assurance) |
| 13 | CI/CD & Automation | Selesai | [Lihat Materi dan Tugas](./13-week-13-ci-cd-automation) |
| 14 | Deployment & Monitoring | Selesai | [Lihat Materi dan Tugas](./14-week-14-deployment-monitoring) |
| 15-16 | Materi dan proyek lanjutan | Belum dikerjakan | - |

## Struktur Setiap Folder Minggu

Semua folder minggu memakai pola yang sama seperti pohon pada modul:

```text
XX-week-XX-nama-materi/
├── README.md            # laporan tiap minggu
├── lib/                 # kode aplikasi Flutter
├── test/                # unit dan widget test
├── docs/                # dokumen pendukung sesuai kebutuhan minggu
├── screenshots/         # tangkapan layar dan bukti verifikasi
├── pubspec.yaml         # dependensi
├── pubspec.lock
└── analysis_options.yaml
```

Minggu 11 dan 12 menambah `integration_test/`, `test_driver/`, dan `tool/`
untuk pengujian di perangkat serta skrip bantu. Minggu 12 juga menyimpan
`coverage/` berisi `lcov.info` hasil `flutter test --coverage`.
Minggu 13 menambahkan pipeline untuk format, analyze, test, build APK/AAB,
serta mengunggah artefak build selama 7 hari. Minggu 14 memakai pipeline yang
sama untuk kandidat rilis `1.3.0+14` dan menambahkan pembungkus Firebase
Analytics/Crashlytics dengan fallback aman ketika project Firebase belum ada.

`pubspec.yaml`, `pubspec.lock`, dan `analysis_options.yaml` sengaja dipertahankan
walau tidak digambar pada pohon modul, supaya `flutter analyze` dan `flutter test`
bisa dijalankan langsung dari folder minggu dan hasilnya dapat diverifikasi.

Folder platform (`android/`, `ios/`, `linux/`, `macos/`, `windows/`, `web/`)
umumnya tidak disimpan karena hanya boilerplate; folder itu bisa dibuat ulang
kapan saja dengan `flutter create .` di folder minggu terkait. Minggu 13 dan 14
menyimpan scaffolding Android agar CI dapat membangun APK/AAB secara mandiri.
Workflow
[`.github/workflows/ci.yml`](.github/workflows/ci.yml) menjalankan
`flutter analyze` dan `flutter test` untuk **semua minggu 1-14** dari folder
minggu masing-masing. Pemeriksaan format (`dart format`) berlaku untuk minggu
8-14 karena kode minggu 1-7 masih memakai gaya formatter lama. Minggu 13 dan 14
juga membangun APK dan AAB lalu menyimpannya sebagai artefak Actions selama
7 hari. Build Minggu 14 memakai debug signing dan tidak mengunggah apa pun ke
Play Console.

### Ringkasan test dan cakupan terbaru

| Minggu | Test otomatis | Cakupan `lib/` | Catatan |
|:---:|---:|---:|---|
| 12 | 84 | 87,9% | Unit, widget, dan integration test perangkat; detail di README Minggu 12. |
| 13 | 85 | Tidak diukur | Unit/widget; APK dan AAB berhasil dibangun lokal dan di CI. |
| 14 | 95 | Tidak diukur | Unit/widget termasuk telemetry; APK/AAB kandidat `1.3.0+14` dibangun. |

Minggu 13 tidak menghitung cakupan karena target codelab minggu ini adalah
otomasi pipeline dan artefak build, bukan pengukuran coverage. Build Minggu 13
memakai debug signing, bukan rilis produksi.

Status CI Minggu 13: hijau pada PR #48 (develop) dan PR #49 (main); workflow
menjalankan format, analyze, test, lalu membangun APK dan AAB. Build memakai
debug signing dan tidak menyatakan rilis Play Store.

Status CI Minggu 14: hijau pada PR #52 (develop) untuk commit `5b62b1f`; workflow
menjalankan format, analyze, 95 test, build APK/AAB, dan mengunggah artefak
`minggu-14-android-builds`. Alur berlanjut ke PR `develop` → `main` dengan
pemeriksaan yang sama. Karena project Firebase dan Play Console tidak tersedia,
build Minggu 14 tidak didistribusikan dan dashboard monitoring tidak
diverifikasi.
