import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/screen_security.dart';
import 'package:week5_offline_notes/core/secure_screen.dart';

void main() {
  setUp(ScreenSecurity.resetForTest);
  tearDown(ScreenSecurity.resetForTest);

  test('flag hanya dilepas setelah pemegang terakhir selesai', () async {
    final calls = <bool>[];
    ScreenSecurity.setApplierForTest((enabled) async => calls.add(enabled));

    await ScreenSecurity.acquire();
    await ScreenSecurity.acquire();

    expect(ScreenSecurity.holders, 2);
    expect(calls, [true]);

    await ScreenSecurity.release();
    expect(ScreenSecurity.holders, 1);
    expect(calls, [true]);

    await ScreenSecurity.release();
    expect(ScreenSecurity.holders, 0);
    expect(calls, [true, false]);
  });

  test('kegagalan platform tidak dilempar ke pemanggil', () async {
    ScreenSecurity.setApplierForTest((_) async => throw StateError('channel'));

    await expectLater(ScreenSecurity.acquire(), completes);
    expect(ScreenSecurity.isEnabled, isFalse);

    await expectLater(ScreenSecurity.release(), completes);
  });

  testWidgets('SecureScreen memasang lalu melepas flag', (tester) async {
    final calls = <bool>[];
    ScreenSecurity.setApplierForTest((enabled) async => calls.add(enabled));

    await tester.pumpWidget(
      const MaterialApp(home: SecureScreen(child: Text('rahasia'))),
    );
    await tester.pump();

    expect(find.text('rahasia'), findsOneWidget);
    expect(calls, [true]);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();

    expect(calls, [true, false]);
  });
}
