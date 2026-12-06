import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/features/assistant/data/api_key_store.dart';

class _FakeSecureStorage implements SecureStorage {
  final Map<String, String> values = {};
  int deleteCalls = 0;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    deleteCalls++;
    values.remove(key);
  }
}

void main() {
  test('menyimpan key tanpa spasi di awal/akhir', () async {
    final storage = _FakeSecureStorage();
    final store = SecureApiKeyStore(storage: storage);

    await store.save('  AIza-rahasia  ');

    expect(storage.values[SecureApiKeyStore.storageKey], 'AIza-rahasia');
    expect(await store.read(), 'AIza-rahasia');
  });

  test('nilai kosong dianggap tidak ada', () async {
    final storage = _FakeSecureStorage()
      ..values[SecureApiKeyStore.storageKey] = '   ';
    final store = SecureApiKeyStore(storage: storage);

    expect(await store.read(), isNull);
  });

  test('menyimpan string kosong menghapus entri lama', () async {
    final storage = _FakeSecureStorage()
      ..values[SecureApiKeyStore.storageKey] = 'lama';
    final store = SecureApiKeyStore(storage: storage);

    await store.save('   ');

    expect(storage.deleteCalls, 1);
    expect(storage.values, isEmpty);
    expect(await store.read(), isNull);
  });

  test('delete memanggil secure storage', () async {
    final storage = _FakeSecureStorage()
      ..values[SecureApiKeyStore.storageKey] = 'lama';
    final store = SecureApiKeyStore(storage: storage);

    await store.delete();

    expect(storage.deleteCalls, 1);
    expect(storage.values, isEmpty);
  });

  test('opsi Android memakai AES-GCM dan namespace tetap', () {
    final options = SecureApiKeyStore.androidOptions.toMap();

    expect(options['storageCipherAlgorithm'], 'AES_GCM_NoPadding');
    expect(
      options['keyCipherAlgorithm'],
      'RSA_ECB_OAEPwithSHA_256andMGF1Padding',
    );
    expect(
      SecureApiKeyStore.androidOptions.storageNamespace,
      'com.example.week5_offline_notes.secure',
    );
  });

  test('opsi iOS tidak ikut sinkronisasi iCloud', () {
    const options = SecureApiKeyStore.iosOptions;

    expect(
      options.accessibility,
      KeychainAccessibility.first_unlock_this_device,
    );
    expect(options.synchronizable, isFalse);
  });
}
