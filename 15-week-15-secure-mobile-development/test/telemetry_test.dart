import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/telemetry.dart';

class _Recorder {
  final List<({String name, Map<String, Object> parameters})> events = [];
  final List<({Object error, String reason, bool fatal})> errors = [];

  bool failEvents = false;
  bool failErrors = false;

  Future<void> logEvent(String name, Map<String, Object> parameters) async {
    if (failEvents) throw StateError('analytics tidak tersedia');
    events.add((name: name, parameters: Map<String, Object>.of(parameters)));
  }

  Future<void> recordError(
    Object error,
    StackTrace stack, {
    required String reason,
    bool fatal = false,
  }) async {
    if (failErrors) throw StateError('crashlytics tidak tersedia');
    errors.add((error: error, reason: reason, fatal: fatal));
  }

  void bind() {
    Telemetry.bindForTest(logEvent: logEvent, recordError: recordError);
  }
}

void main() {
  setUp(Telemetry.resetForTest);
  tearDown(Telemetry.resetForTest);

  test('mengirim note_created hanya dengan parameter sumber', () async {
    final recorder = _Recorder()..bind();

    final sent = await Telemetry.logNoteCreated(source: 'quick_add');

    expect(sent, isTrue);
    expect(recorder.events, hasLength(1));
    expect(recorder.events.single.name, 'note_created');
    expect(recorder.events.single.parameters, {'source': 'quick_add'});
  });

  test('event beta memakai layar settings, bukan data pengguna', () async {
    final recorder = _Recorder()..bind();

    final sent = await Telemetry.logBetaFeedback();

    expect(sent, isTrue);
    expect(recorder.events.single.name, 'beta_feedback_sent');
    expect(recorder.events.single.parameters, {'screen_name': 'settings'});
  });

  test('tanpa Firebase, pengiriman menjadi no-op yang aman', () async {
    final recorder = _Recorder();

    final sent = await Telemetry.logNoteCreated(source: 'dialog');
    final errorSent = await Telemetry.recordTestError();

    expect(sent, isFalse);
    expect(errorSent, isFalse);
    expect(recorder.events, isEmpty);
    expect(recorder.errors, isEmpty);
    expect(Telemetry.isActive, isFalse);
    expect(Telemetry.status, 'Belum diinisialisasi');
  });

  test('kegagalan Analytics tidak dilempar ke pemanggil', () async {
    final recorder = _Recorder()
      ..failEvents = true
      ..bind();

    final sent = await Telemetry.logNoteCreated(source: 'dialog');

    expect(sent, isFalse);
    expect(recorder.events, isEmpty);
  });

  test(
    'error uji dikirim sebagai non-fatal tanpa menjatuhkan aplikasi',
    () async {
      final recorder = _Recorder()..bind();

      final sent = await Telemetry.recordTestError();

      expect(sent, isTrue);
      expect(recorder.errors, hasLength(1));
      expect(recorder.errors.single.error, isA<StateError>());
      expect(recorder.errors.single.reason, 'uji_non_fatal_beta');
      expect(recorder.errors.single.fatal, isFalse);
    },
  );

  test('kegagalan Crashlytics dilaporkan sebagai hasil false', () async {
    final recorder = _Recorder()
      ..failErrors = true
      ..bind();

    final sent = await Telemetry.recordTestError();

    expect(sent, isFalse);
    expect(recorder.errors, isEmpty);
  });

  test(
    'tanpa persetujuan, sender terpasang pun tidak mengirim apa pun',
    () async {
      final recorder = _Recorder();
      Telemetry.bindForTest(
        logEvent: recorder.logEvent,
        recordError: recorder.recordError,
        consent: false,
      );

      expect(Telemetry.consent, isFalse);
      expect(await Telemetry.logNoteCreated(source: 'quick_add'), isFalse);
      expect(await Telemetry.recordTestError(), isFalse);
      expect(recorder.events, isEmpty);
      expect(recorder.errors, isEmpty);
    },
  );

  test('mencabut persetujuan menghentikan pengiriman berikutnya', () async {
    final recorder = _Recorder()..bind();

    final allowed = await Telemetry.setConsent(false);

    expect(allowed, isFalse);
    expect(Telemetry.consent, isFalse);
    expect(await Telemetry.logBetaFeedback(), isFalse);
    expect(recorder.events, isEmpty);
  });
}
