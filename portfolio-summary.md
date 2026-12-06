# Ringkasan Portofolio Pemrograman Mobile

**Mahasiswa:** Ahmad Zainudin Fanani — **NIM:** 244107020051<br>
**Basis aplikasi utama:** `week5_offline_notes`, aplikasi catatan offline-first.

## Perjalanan Minggu 1–13

| Rentang | Hasil yang dapat ditunjukkan |
| :--- | :--- |
| 1–3 — fondasi Flutter | Profil mahasiswa, layout adaptif satu/dua kolom, ToDo, navigasi GoRouter, dan state AsyncValue Riverpod. |
| 4–6 — data dan perangkat | REST API dengan Dio/pagination; catatan SQLite offline-first dan cache; secure storage, autentikasi demo, serta FCM dengan konfigurasi Firebase opsional. |
| 7–8 — struktur dan review | Clean Architecture feature-first, pemisahan domain/data/presentation, review dan perbaikan validasi melalui PR. |
| 9–10 — pencarian dan AI | Pencarian judul dengan empty state; asisten Gemini streaming dengan API key di secure storage, konteks judul opt-in, dan kontrol permintaan. |
| 11–12 — kualitas | Profiling di Android 13 dengan 1.500 catatan; optimasi rebuild/layout/pagination; 84 unit/widget test, integration test perangkat, dan 87,9% cakupan `lib/`. |
| 13 — otomasi build | Workflow GitHub Actions untuk format, analyze, test, APK, AAB, serta artefak 7 hari. Lokal: 85 test lulus, APK/AAB terbangun dan dipasang pada perangkat `2209116AG`. |

## Status saat ini

Minggu 13 sudah dirilis ke `main` melalui PR #49 dan ditandai tag `v1.2.0`.
Workflow CI hijau untuk seluruh minggu 1–13, termasuk build APK dan AAB.
Hasil build memakai debug signing; distribusi Play Store dan signing produksi
belum dilakukan. Minggu 14–16 belum dikerjakan.

Laporan terperinci tersedia pada folder masing-masing minggu, khususnya laporan
Minggu 12 dan [`13-week-13-ci-cd-automation/README.md`](13-week-13-ci-cd-automation/README.md).
