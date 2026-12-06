# Referensi Minggu 13 — CI/CD & Automation

- [Codelab Minggu 13: CI/CD & Automation](https://jti-polinema.github.io/flutter-codelab/13-minggu-13-ci-cd-automation/index.html#0) — tujuan, workflow, build APK/AAB, versioning, artifact, secret, dan tugas.
- [GitHub Actions](https://docs.github.com/actions) — event workflow, permission, dan runner.
- [Upload workflow artifacts](https://github.com/actions/upload-artifact) — pengarsipan APK/AAB dari workflow.
- [Flutter continuous delivery](https://docs.flutter.dev/deployment/cd) — panduan build dan distribusi Flutter.
- [Build and release an Android app](https://docs.flutter.dev/deployment/android) — Android signing dan keluaran AAB.
- [Using secrets in GitHub Actions](https://docs.github.com/actions/security-guides/using-secrets-in-github-actions) — menjaga token dan signing material.
- [Semantic Versioning](https://semver.org/) — pemaknaan versi `1.2.0`; build number `13` berada setelah tanda `+` pada `pubspec.yaml`.

Catatan praktik: `--dart-define` mengompilasi nilai ke aplikasi klien sehingga
bukan tempat menyimpan credential rahasia. Keystore dan password harus berada
di secret yang dibatasi pada workflow rilis, tidak di commit atau dicetak pada
log.
