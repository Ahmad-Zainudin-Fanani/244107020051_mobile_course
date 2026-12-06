/// Utilitas untuk menghapus data sensitif dari teks sebelum ditampilkan ke
/// pengguna atau ditulis ke log.
///
/// Fokusnya adalah pola yang paling mungkin bocor dari aplikasi ini:
/// API key Google, bearer token, pasangan `key=value` rahasia, dan alamat
/// email. Redaksi bersifat konservatif: lebih baik menyembunyikan sebagian
/// teks daripada membocorkan kredensial.
class SensitiveData {
  SensitiveData._();

  static const redactionMarker = '[REDACTED]';

  static final List<RegExp> _patterns = [
    // Google API key (Gemini/Firebase), mis. AIzaSy...
    RegExp(r'AIza[0-9A-Za-z_\-]{20,}'),
    // Header bearer token.
    RegExp(r'\bBearer\s+[A-Za-z0-9\-._~+/]+=*', caseSensitive: false),
    // Pasangan kunci rahasia: api_key=..., token: "...", password=...
    RegExp(
      r'''(?:api[_-]?key|access[_-]?token|refresh[_-]?token|token|secret|password)['"]?\s*[:=]\s*['"]?[^\s'",}]+''',
      caseSensitive: false,
    ),
    // Alamat email.
    RegExp(r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}'),
  ];

  /// Mengembalikan [input] dengan semua pola sensitif diganti penanda redaksi.
  static String redact(String input) {
    var result = input;
    for (final pattern in _patterns) {
      result = result.replaceAll(pattern, redactionMarker);
    }
    return result;
  }

  /// Versi aman untuk objek apa pun, termasuk `null`.
  static String redactObject(Object? value) => redact('$value');
}
