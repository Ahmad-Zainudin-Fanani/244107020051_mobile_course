import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/sensitive_data.dart';

void main() {
  test('menyembunyikan Google API key', () {
    const input =
        'gagal memanggil dengan AIzaSyABCDEFGHIJKLMNOPQRSTUVWXYZ12345';

    final output = SensitiveData.redact(input);

    expect(output, isNot(contains('AIzaSy')));
    expect(output, contains(SensitiveData.redactionMarker));
  });

  test('menyembunyikan bearer token', () {
    const input = 'Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.payload.sig';

    final output = SensitiveData.redact(input);

    expect(output, isNot(contains('eyJhbGci')));
    expect(output, contains(SensitiveData.redactionMarker));
  });

  test('menyembunyikan pasangan kunci rahasia', () {
    const input = 'api_key=rahasia123 token: "abc" password=hunter2';

    final output = SensitiveData.redact(input);

    expect(output, isNot(contains('rahasia123')));
    expect(output, isNot(contains('hunter2')));
    expect(output, isNot(contains('abc')));
  });

  test('menyembunyikan alamat email', () {
    const input = 'dikirim oleh budi.santoso@example.com';

    final output = SensitiveData.redact(input);

    expect(output, isNot(contains('budi.santoso')));
    expect(output, contains(SensitiveData.redactionMarker));
  });

  test('teks biasa tidak berubah', () {
    const input = 'Layanan AI sedang sibuk. Coba lagi nanti.';

    expect(SensitiveData.redact(input), input);
  });

  test('redactObject aman untuk nilai null', () {
    expect(SensitiveData.redactObject(null), 'null');
  });
}
