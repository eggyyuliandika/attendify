// ignore_for_file: avoid_print, await_only_futures

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:attended_neww/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Suppress asset errors untuk test
  setUp(() {
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exception.toString().contains('Unable to load asset')) {
        // Ignore asset errors during test
        return;
      }
      FlutterError.presentError(details);
    };
  });

  group('Attendify Complete Flow - Signup & Attendance', () {
    testWidgets('Complete flow: Signup -> Attendance -> Success',
        (WidgetTester tester) async {
      print('🚀 Starting app...');
      app.main();
      await tester.pumpAndSettle();

      print('📝 Tapping SIGN UP...');
      await tester.tap(find.text('SIGN UP'));
      await tester.pumpAndSettle();

      print('✍️ Filling signup form...');
      await tester.enterText(
          find.widgetWithText(TextField, 'ID Pegawai'), 'TEST001');
      await tester.enterText(
          find.widgetWithText(TextField, 'Nama'), 'Test User');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(Key('radioLakiLaki')));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('ddStaff')).last);
      await tester.pumpAndSettle();

      print('✅ Submitting signup...');
      await tester.tap(find.text('Submit'), warnIfMissed: false);
      await tester.pumpAndSettle();
      await tester.pump(Duration(seconds: 2));
      await tester.pumpAndSettle();

      print('🎉 Verifying signup success...');
      expect(find.text('Akun Berhasil Dibuat'), findsOneWidget);
      expect(find.text('Lanjut Absen'), findsOneWidget);

      print('📸 Starting attendance flow...');
      await tester.tap(find.text('Lanjut Absen'));
      await tester.pumpAndSettle();
      await tester.pump(Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('Set Location'), findsOneWidget);

      print('📷 Taking photo...');
      final cameraIcon = find.byIcon(Icons.camera_alt);
      if (cameraIcon.evaluate().isEmpty) {
        final cameraButton = find.byType(IconButton).first;
        await tester.tap(cameraButton);
      } else {
        await tester.tap(cameraIcon);
      }
      await tester.pumpAndSettle();
      await tester.pump(Duration(seconds: 2));
      await tester.pumpAndSettle();

      print('📍 Setting location...');
      final setLocationButton = find.text('Set Location');
      expect(setLocationButton, findsOneWidget);
      await tester.tap(setLocationButton);
      await tester.pumpAndSettle();
      await tester.pump(Duration(seconds: 2));
      await tester.pumpAndSettle();

      print('✅ Submitting attendance...');
      await tester.ensureVisible(find.text('Submit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit'), warnIfMissed: false);
      await tester.pumpAndSettle();
      await tester.pump(Duration(seconds: 3));
      await tester.pumpAndSettle();

      print('🎊 Verifying attendance success...');
      expect(find.text('Absensi Berhasil'), findsOneWidget);
      expect(find.text('Test User'), findsOneWidget);
      expect(find.text('TEST001'), findsOneWidget);
      expect(find.text('Kembali ke Home'), findsOneWidget);

      print('✅✅✅ Complete flow test PASSED!');
    });
  });
}
