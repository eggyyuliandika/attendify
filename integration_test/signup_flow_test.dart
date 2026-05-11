import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:attended_neww/main.dart' as app;

void main() {
  // WAJIB: Initialize integration test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Attendify Sign Up Flow', () {
    testWidgets('Complete signup flow test', (WidgetTester tester) async {
      // 1. Launch app
      app.main();
      await tester.pumpAndSettle();

      // 2. Verify landing page
      expect(find.text('Attendify'), findsOneWidget);
      expect(find.text('Fast • Secure • Accurate'), findsOneWidget);

      // 3. Tap SIGN UP button
      await tester.tap(find.text('SIGN UP'));
      await tester.pumpAndSettle();

      // 4. Verify signup form appears
      expect(find.text('Get Started'), findsOneWidget);

      // 5. Fill ID Pegawai
      final idField = find.widgetWithText(TextField, 'ID Pegawai');
      await tester.enterText(idField, 'EMP001');
      await tester.pumpAndSettle();

      // 6. Fill Nama
      final namaField = find.widgetWithText(TextField, 'Nama');
      await tester.enterText(namaField, 'John Doe');
      await tester.pumpAndSettle();

      // 7. Select gender - Laki-laki
      final lakiLakiRadio = find.byType(Radio<String>).first;
      await tester.tap(lakiLakiRadio);
      await tester.pumpAndSettle();

      // 8. Select Bidang dropdown (jika perlu)
      //await tester.tap(find.text('Staff'));
      // await tester.pumpAndSettle();

      // 9. Submit form
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // 10. Verify success (sesuaikan dengan app Anda)
      expect(find.text('Akun Berhasil Dibuat'), findsOneWidget);
    });

    testWidgets('Test with Perempuan gender', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.text('SIGN UP'));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextField, 'ID Pegawai'), 'EMP002');
      await tester.enterText(
          find.widgetWithText(TextField, 'Nama'), 'Jane Doe');

      final perempuanRadio = find.byType(Radio<String>).at(1);
      await tester.tap(perempuanRadio);
      await tester.pumpAndSettle();

      //  await tester.tap(find.text('Staff'));
      //await tester.pumpAndSettle();

      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
    });
  });
}
