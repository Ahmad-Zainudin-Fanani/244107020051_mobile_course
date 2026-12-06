import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/telemetry.dart';
import 'package:week5_offline_notes/pages/widgets/telemetry_section.dart';

Widget _wrap({
  required bool consent,
  required ValueChanged<bool> onConsentChanged,
}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: TelemetrySection(
          consent: consent,
          onConsentChanged: onConsentChanged,
        ),
      ),
    ),
  );
}

void main() {
  setUp(Telemetry.resetForTest);
  tearDown(Telemetry.resetForTest);

  testWidgets('default menolak telemetri dan menonaktifkan tombol kirim', (
    tester,
  ) async {
    final changes = <bool>[];

    await tester.pumpWidget(
      _wrap(consent: false, onConsentChanged: changes.add),
    );
    await tester.pumpAndSettle();

    expect(find.text('NONAKTIF'), findsOneWidget);
    expect(
      find.text('Nonaktif. Tidak ada data yang dikirim ke Firebase.'),
      findsOneWidget,
    );

    final betaButton = tester.widget<FilledButton>(
      find.byKey(const Key('telemetry-beta-event')),
    );
    expect(betaButton.onPressed, isNull);

    await tester.tap(find.byKey(const Key('telemetry-consent-switch')));
    await tester.pumpAndSettle();

    expect(changes, [true]);
  });

  testWidgets('sakelar izin memanggil callback saat dimatikan', (tester) async {
    final changes = <bool>[];

    await tester.pumpWidget(
      _wrap(consent: true, onConsentChanged: changes.add),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Aktif atas izin Anda. Hanya data teknis, tanpa isi catatan.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('telemetry-consent-switch')));
    await tester.pumpAndSettle();

    expect(changes, [false]);
  });

  testWidgets('mengirim event beta dan error non-fatal saat diizinkan aktif', (
    tester,
  ) async {
    final events = <String>[];
    final errors = <String, bool>{};

    Telemetry.bindForTest(
      logEvent: (name, parameters) async {
        events.add('$name:${parameters['screen_name']}');
      },
      recordError: (error, stack, {required reason, fatal = false}) async {
        errors[reason] = fatal;
      },
    );

    await tester.pumpWidget(_wrap(consent: true, onConsentChanged: (_) {}));
    await tester.pumpAndSettle();

    expect(find.text('AKTIF'), findsOneWidget);

    await tester.tap(find.byKey(const Key('telemetry-beta-event')));
    await tester.pumpAndSettle();

    expect(events, ['beta_feedback_sent:settings']);
    expect(find.text('Event beta_feedback_sent diproses SDK.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('telemetry-test-error')));
    await tester.pumpAndSettle();

    expect(errors, {'uji_non_fatal_beta': false});
    expect(find.text('Error non-fatal uji terkirim.'), findsOneWidget);
  });
}
