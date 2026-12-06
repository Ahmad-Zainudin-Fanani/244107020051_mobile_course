import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Kontrak penyimpanan API key.
///
/// Dipisah dari implementasi supaya test tidak membutuhkan platform channel
/// Android/iOS.
abstract class ApiKeyStore {
  Future<String?> read();
  Future<void> save(String apiKey);
  Future<void> delete();
}

/// Abstraksi tipis di atas secure storage platform.
///
/// Disembunyikan di balik antarmuka agar [SecureApiKeyStore] dapat diuji tanpa
/// MethodChannel. Implementasi nyata ada di [FlutterSecureStorageAdapter].
abstract class SecureStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Implementasi [SecureStorage] yang memakai Keystore (Android) dan Keychain
/// (iOS) melalui `flutter_secure_storage`.
class FlutterSecureStorageAdapter implements SecureStorage {
  const FlutterSecureStorageAdapter(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Menyimpan API key di secure storage perangkat (Keystore/Keychain).
///
/// Key tidak pernah ditulis ke kode sumber, file konfigurasi, atau repo.
/// Enkripsi memakai AES-GCM dengan kunci yang dibungkus kunci RSA di Android
/// Keystore. Di iOS, entri Keychain tidak ikut sinkronisasi iCloud dan hanya
/// dapat dibaca setelah perangkat pertama kali dibuka.
class SecureApiKeyStore implements ApiKeyStore {
  SecureApiKeyStore({SecureStorage? storage})
    : _storage = storage ?? _defaultStorage();

  /// Nama entri di secure storage.
  static const storageKey = 'gemini_api_key';

  /// Namespace tetap agar kunci tidak bertabrakan dengan paket lain.
  static const androidOptions = AndroidOptions(
    storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
    keyCipherAlgorithm:
        KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
    storageNamespace: 'com.example.week5_offline_notes.secure',
  );

  static const iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
    synchronizable: false,
  );

  static SecureStorage _defaultStorage() {
    return const FlutterSecureStorageAdapter(
      FlutterSecureStorage(aOptions: androidOptions, iOptions: iosOptions),
    );
  }

  final SecureStorage _storage;

  @override
  Future<String?> read() async {
    final value = await _storage.read(storageKey);
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  Future<void> save(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await delete();
      return;
    }
    await _storage.write(storageKey, trimmed);
  }

  @override
  Future<void> delete() => _storage.delete(storageKey);
}
