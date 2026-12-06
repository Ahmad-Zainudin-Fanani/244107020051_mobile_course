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

/// Pembungkus tipis Firebase Analytics dan Crashlytics.
///
/// Aplikasi tetap dapat berjalan bila inisialisasi Firebase gagal. Dalam kasus
/// itu, [initialize] menangkap kegagalan dan pengiriman telemetry menjadi
/// no-op, sehingga layanan monitoring tidak menjatuhkan aplikasi beta.
class Telemetry {
  Telemetry._();

  static const _noteCreatedEvent = 'note_created';
  static const _betaFeedbackEvent = 'beta_feedback_sent';
  static const _configuredStatus =
      'SDK Firebase siap — dashboard Analytics belum diverifikasi';
  static const _unavailableStatus =
      'Tidak aktif — Firebase belum dikonfigurasi';

  static bool _active = false;
  static String _status = 'Belum diinisialisasi';
  static TelemetryEventSender? _eventSender;
  static TelemetryErrorSender? _errorSender;

  static bool get isActive => _active;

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

  static Future<void> initialize() async {
    if (_active) return;

    try {
      final options =
          _optionsFromDefines() ?? DefaultFirebaseOptions.currentPlatform;
      await Firebase.initializeApp(options: options)
          .timeout(const Duration(seconds: 8));
      final analytics = FirebaseAnalytics.instance;
      final crashlytics = FirebaseCrashlytics.instance;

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

  static void _bind({
    required TelemetryEventSender logEvent,
    required TelemetryErrorSender recordError,
  }) {
    _eventSender = logEvent;
    _errorSender = recordError;
  }

  static void _installErrorHandlers(FirebaseCrashlytics crashlytics) {
    final previousFlutterError = FlutterError.onError;

    FlutterError.onError = (details) {
      unawaited(crashlytics.recordFlutterFatalError(details));
      if (previousFlutterError != null) {
        previousFlutterError(details);
      } else {
        FlutterError.presentError(details);
      }
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        crashlytics.recordError(
          error,
          stack,
          reason: 'platform_error',
          fatal: true,
        ),
      );
      return true;
    };
  }

  static Future<bool> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    final sender = _eventSender;
    if (!_active || sender == null) return false;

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
    if (!_active || sender == null) return false;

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
  }) {
    _bind(logEvent: logEvent, recordError: recordError);
    _active = true;
    _status = status;
  }

  @visibleForTesting
  static void resetForTest() {
    _active = false;
    _eventSender = null;
    _errorSender = null;
    _status = 'Belum diinisialisasi';
  }
}
