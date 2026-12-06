import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/telemetry.dart';

import 'support/note_fakes.dart';
import 'support/notes_test_harness.dart';

void main() {
  final events = <({String name, Map<String, Object> parameters})>[];

  setUp(() {
    Telemetry.resetForTest();
    events.clear();
    Telemetry.bindForTest(
      logEvent: (name, parameters) async {
        events.add((
          name: name,
          parameters: Map<String, Object>.of(parameters),
        ));
      },
      recordError: (error, stack, {required reason, fatal = false}) async {},
    );
  });

  tearDown(Telemetry.resetForTest);

  testWidgets('mencatat note_created setelah simpan lewat dialog', (
    tester,
  ) async {
    await pumpNotesPage(tester, FakeNoteRepository());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-note-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('add-note-title')),
      'Catatan beta lewat dialog',
    );
    await tester.tap(find.byKey(const Key('add-note-save')));
    await tester.pumpAndSettle();

    expect(events, hasLength(1));
    expect(events.single.name, 'note_created');
    expect(events.single.parameters, {'source': 'dialog'});
  });

  testWidgets('mencatat note_created setelah simpan lewat quick add', (
    tester,
  ) async {
    await pumpNotesPage(tester, FakeNoteRepository());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('quick-add-field')),
      'Catatan beta lewat quick add',
    );
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pumpAndSettle();

    expect(events, hasLength(1));
    expect(events.single.name, 'note_created');
    expect(events.single.parameters, {'source': 'quick_add'});
  });
}
