import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/note_fakes.dart';
import 'support/notes_test_harness.dart';

void main() {
  testWidgets('alur utama menyimpan catatan dan menampilkannya di daftar', (
    tester,
  ) async {
    final repository = FakeNoteRepository();
    await pumpNotesPage(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-note-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('add-note-title')),
      'Catatan kandidat rilis',
    );
    await tester.tap(find.byKey(const Key('add-note-save')));
    await tester.pumpAndSettle();

    expect(repository.addCalls, 1);
    expect(find.text('Catatan kandidat rilis'), findsOneWidget);
    expect(find.text('Buat Catatan Baru'), findsNothing);
  });
}
