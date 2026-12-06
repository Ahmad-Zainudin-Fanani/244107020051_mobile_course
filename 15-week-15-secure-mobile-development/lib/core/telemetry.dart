import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

typedef TelemetryEventSender = Future<void> Function(
  String name,
  Map<String, Object> parameters,
);

typedef TelemetryErrorSender = Future<void> Function(
  Object error,
  StackTrace stack, {
  required String reason,
  bool fatal,
});

/// Pembungkus tipis Firebase Analytics dan Crashlytics dengan persetujuan
/// pengguna (opt-in).
///
/// Aplikasi tetap dapat berjalan bila inisialisasi Firebase gagal. Selama
/// pengguna belum memberi izin, Firebase tidak diinisialisasi dan semua
/// pengiriman menjadi no-op. Izin disimpan oleh [PrefsRepository] dan
/// diterapkan kembali saat aplikasi dimulai.
class Telemetry {
  Telemetry._();

  static const _noteCreatedEvent = 'note_created';
  static const _betaFeedbackEvent = 'beta_feedback_sent';
  static const _configuredStatus = 'Aktif — telemetri diizinkan pengguna';
  static const _unavailableStatus =
      'Tidak aktif — Firebase belum dikonfigurasi';
  static const _disabledStatus = 'Nonaktif — telemetri belum diizinkan';

  static bool _active = false;
  static bool _consent = false;
  static String _status = 'Belum diinisialisasi';
  static TelemetryEventSender? _eventSender;
  static TelemetryErrorSender? _errorSender;
  static FirebaseAnalytics? _analytics;
  static FirebaseCrashlytics? _crashlytics;
  static bool _handlersInstalled = false;

  static bool get isActive => _active;
  static bool get consent => _consent;
  static String get status => _status;

  /// Opsi dari `--dart-define` dapat mengganti konfigurasi client publik
  /// `firebase_options.dart` untuk build khusus. Build biasa memakai opsi
  /// bawaan dan tidak membutuhkan `google-services.json`.
  static FirebaseOptions? _optionsFromDefines() {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const messagingSenderId = String.fromEnvironment(
      'FIREBASE_MESSAGING_SENDER_ID',
    );
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
    const storageBucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

    if (apiKey.isEmpty ||
        appId.isEmpty ||
        messagingSenderId.isEmpty ||
        projectId.isEmpty) {
      return null;
    }

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
    );
  }

  /// Menyiapkan telemetry sesuai pilihan pengguna.
  ///
  /// [consent] berasal dari preferensi lokal dan default-nya `false`. Bila
  /// pengguna belum setuju, Firebase tidak disentuh sama sekali.
  static Future<void> initialize({bool consent = false}) async {
    _consent = consent;
    if (!consent) {
      _status = _disabledStatus;
      return;
    }
    await _start();
  }

  /// Mengubah persetujuan saat aplikasi berjalan.
  ///
  /// Mengembalikan `true` bila telemetry siap mengirim setelah perubahan.
  static Future<bool> setConsent(bool consent) async {
    _consent = consent;
    if (!consent) {
      _active = false;
      _status = _disabledStatus;
      await _applyCollection(false);
      return false;
    }
    await _start();
    return _active;
  }

  static Future<void> _start() async {
    if (_active) {
      await _applyCollection(true);
      return;
    }

    try {
      final options =
          _optionsFromDefines() ?? DefaultFirebaseOptions.currentPlatform;
      await Firebase.initializeApp(options: options)
          .timeout(const Duration(seconds: 8));
      final analytics = FirebaseAnalytics.instance;
      final crashlytics = FirebaseCrashlytics.instance;

      _analytics = analytics;
      _crashlytics = crashlytics;
      await analytics.setAnalyticsCollectionEnabled(true);
      await crashlytics.setCrashlyticsCollectionEnabled(true);

      _bind(
        logEvent: (name, parameters) =>
            analytics.logEvent(name: name, parameters: parameters),
        recordError: (error, stack, {required reason, fatal = false}) =>
            crashlytics.recordError(error, stack, reason: reason, fatal: fatal),
      );
      _installErrorHandlers(crashlytics);
      _active = true;
      _status = _configuredStatus;
    } catch (error) {
      _active = false;
      _eventSender = null;
      _errorSender = null;
      _status = _unavailableStatus;
      if (kDebugMode) {
        debugPrint(
          '[Telemetry] Firebase belum siap (${error.runtimeType}); '
          'aplikasi berjalan tanpa monitoring.',
        );
      }
    }
  }

  static Future<void> _applyCollection(bool enabled) async {
    final analytics = _analytics;
    final crashlytics = _crashlytics;
    try {
      if (analytics != null) {
        await analytics.setAnalyticsCollectionEnabled(enabled);
      }
      if (crashlytics != null) {
        await crashlytics.setCrashlyticsCollectionEnabled(enabled);
      }
    } catch (error) {
      // Kegagalan mematikan collection tidak boleh menjatuhkan aplikasi.
      if (kDebugMode) {
        debugPrint(
          '[Telemetry] Gagal mengubah status collection '
          '(${error.runtimeType}).',
        );
      }
    }
  }

  static void _bind({
    required TelemetryEventSender logEvent,
    required TelemetryErrorSender recordError,
  }) {
    _eventSender = logEvent;
    _errorSender = recordError;
  }

  static void _installErrorHandlers(FirebaseCrashlytics crashlytics) {
    // Jangan membungkus handler berulang kali saat pengguna mencabut lalu
    // memberi izin kembali; pembungkusan ganda akan menggandakan laporan error.
    if (_handlersInstalled) return;
    _handlersInstalled = true;
    final previousFlutterError = FlutterError.onError;

    FlutterError.onError = (details) {
      if (_active && _consent) {
        unawaited(crashlytics.recordFlutterFatalError(details));
      }
      if (previousFlutterError != null) {
        previousFlutterError(details);
      } else {
        FlutterError.presentError(details);
      }
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      if (_active && _consent) {
        unawaited(
          crashlytics.recordError(
            error,
            stack,
            reason: 'platform_error',
            fatal: true,
          ),
        );
      }
      return true;
    };
  }

  static Future<bool> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    final sender = _eventSender;
    if (!_active || !_consent || sender == null) return false;

    try {
      await sender(name, parameters ?? const <String, Object>{});
      return true;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[Telemetry] Event $name gagal (${error.runtimeType}).');
      }
      return false;
    }
  }

  static Future<bool> recordError(
    Object error,
    StackTrace stack, {
    required String reason,
    bool fatal = false,
  }) async {
    final sender = _errorSender;
    if (!_active || !_consent || sender == null) return false;

    try {
      await sender(error, stack, reason: reason, fatal: fatal);
      return true;
    } catch (failure) {
      if (kDebugMode) {
        debugPrint('[Telemetry] Laporan error gagal (${failure.runtimeType}).');
      }
      return false;
    }
  }

  /// Event ini hanya membawa asal pembuatan catatan, bukan judul atau isi.
  static Future<bool> logNoteCreated({required String source}) {
    return logEvent(_noteCreatedEvent, parameters: {'source': source});
  }

  /// Umpan balik beta tidak membawa identitas pengguna maupun isi catatan.
  static Future<bool> logBetaFeedback() {
    return logEvent(
      _betaFeedbackEvent,
      parameters: {'screen_name': 'settings'},
    );
  }

  /// Non-fatal buatan untuk memastikan jalur Crashlytics dapat dipanggil.
  /// Hanya ditampilkan pada build debug dan tidak pernah menjatuhkan aplikasi.
  static Future<bool> recordTestError() {
    return recordError(
      StateError('Uji error non-fatal dari halaman Pengaturan'),
      StackTrace.current,
      reason: 'uji_non_fatal_beta',
    );
  }

  @visibleForTesting
  static void bindForTest({
    required TelemetryEventSender logEvent,
    required TelemetryErrorSender recordError,
    String status = _configuredStatus,
    bool consent = true,
  }) {
    _bind(logEvent: logEvent, recordError: recordError);
    _active = true;
    _consent = consent;
    _status = status;
  }

  @visibleForTesting
  static void resetForTest() {
    _active = false;
    _consent = false;
    _eventSender = null;
    _errorSender = null;
    _analytics = null;
    _crashlytics = null;
    _handlersInstalled = false;
    _status = 'Belum diinisialisasi';
  }
}
