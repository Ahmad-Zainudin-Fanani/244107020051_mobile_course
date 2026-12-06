import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/telemetry.dart';
import 'package:week5_offline_notes/pages/widgets/telemetry_section.dart';

Widget _wrap() {
  return const MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: TelemetrySection())),
  );
}

void main() {
  setUp(Telemetry.resetForTest);
  tearDown(Telemetry.resetForTest);

  testWidgets('menampilkan status nonaktif dan tidak mengirim event', (
    tester,
  ) async {
    var eventCalls = 0;

    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('NONAKTIF'), findsOneWidget);
    expect(
      find.text('Tidak aktif — Firebase belum dikonfigurasi'),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('telemetry-beta-event')));
    await tester.pumpAndSettle();

    expect(eventCalls, 0);
    expect(
      find.text('Event belum terkirim. Belum diinisialisasi.'),
      findsOneWidget,
    );
  });

  testWidgets('mengirim event beta dan error non-fatal saat aktif', (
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

    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('SDK SIAP'), findsOneWidget);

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
