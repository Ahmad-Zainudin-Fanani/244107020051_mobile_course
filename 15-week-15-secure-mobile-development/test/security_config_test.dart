import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  group('AndroidManifest', () {
    late String manifest;

    setUpAll(() {
      manifest = _read('android/app/src/main/AndroidManifest.xml');
    });

    test('backup dan transfer data dimatikan', () {
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, contains('android:fullBackupContent="false"'));
      expect(
        manifest,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );
    });

    test('cleartext HTTP dilarang dan network security config dipasang', () {
      expect(manifest, contains('android:usesCleartextTraffic="false"'));
      expect(
        manifest,
        contains(
          'android:networkSecurityConfig="@xml/network_security_config"',
        ),
      );
    });

    test('izin advertensi dihapus secara eksplisit', () {
      for (final permission in [
        'com.google.android.gms.permission.AD_ID',
        'android.permission.ACCESS_ADSERVICES_ATTRIBUTION',
        'android.permission.ACCESS_ADSERVICES_AD_ID',
      ]) {
        expect(manifest, contains(permission));
        expect(manifest, contains('tools:node="remove"'));
      }
    });

    test('FirebaseInitProvider dihapus agar Firebase tidak auto-init', () {
      expect(
        manifest,
        contains('com.google.firebase.provider.FirebaseInitProvider'),
      );
      expect(
        manifest,
        contains(
          'android:authorities="\${applicationId}.firebaseinitprovider"',
        ),
      );
      expect(manifest, contains('tools:node="remove"'));
    });

    test('koleksi Analytics dimatikan dan ditunda sampai izin', () {
      for (final entry in {
        'firebase_analytics_collection_enabled': 'false',
        'firebase_analytics_collection_deferred': 'true',
        'google_analytics_adid_collection_enabled': 'false',
        'google_analytics_ssaid_collection_enabled': 'false',
      }.entries) {
        expect(
          manifest,
          contains('android:name="${entry.key}"'),
          reason: '${entry.key} harus dideklarasikan',
        );
        expect(
          manifest,
          contains('android:value="${entry.value}"'),
          reason: '${entry.key} harus bernilai ${entry.value}',
        );
      }
    });
  });

  group('network_security_config.xml', () {
    late String config;

    setUpAll(() {
      config = _read(
        'android/app/src/main/res/xml/network_security_config.xml',
      );
    });

    test('menolak cleartext', () {
      expect(config, contains('cleartextTrafficPermitted="false"'));
    });

    test('hanya memercayai certificate authority sistem', () {
      expect(config, contains('<certificates src="system" />'));
      expect(config, isNot(contains('src="user"')));
    });
  });

  group('data_extraction_rules.xml', () {
    late String rules;

    setUpAll(() {
      rules = _read('android/app/src/main/res/xml/data_extraction_rules.xml');
    });

    test('mengecualikan seluruh data dari cloud backup dan transfer', () {
      expect(rules, contains('<cloud-backup>'));
      expect(rules, contains('<device-transfer>'));
      expect(rules, contains('<exclude domain="sharedpref" path="." />'));
      expect(rules, contains('<exclude domain="database" path="." />'));
    });
  });

  group('build.gradle.kts release', () {
    late String gradle;

    setUpAll(() {
      gradle = _read('android/app/build.gradle.kts');
    });

    test('minify, shrink resource, dan non-debuggable aktif', () {
      expect(gradle, contains('isMinifyEnabled = true'));
      expect(gradle, contains('isShrinkResources = true'));
      expect(gradle, contains('isDebuggable = false'));
    });

    test('aturan ProGuard kustom dipakai', () {
      expect(gradle, contains('proguard-android-optimize.txt'));
      expect(gradle, contains('proguard-rules.pro'));
      expect(File('android/app/proguard-rules.pro').existsSync(), isTrue);
    });

    test('kredensial rilis dibaca dari file lokal, bukan hardcoded', () {
      expect(gradle, contains('key.properties'));
      expect(gradle, contains('keystorePropertiesFile.exists()'));
    });
  });
}
