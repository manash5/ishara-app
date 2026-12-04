import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/widgets/widgets.dart';
import 'package:ishara_app/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/pump_themed.dart';
import 'auth_screen_harness.dart';

Finder _button(String label) => find.widgetWithText(IsharaButton, label);

bool _enabled(WidgetTester tester, String label) =>
    tester.widget<IsharaButton>(_button(label)).onPressed != null;

void main() {
  for (final mode in themeModes) {
    testWidgets('shows where the code went (${mode.name})', (tester) async {
      await pumpAuthScreen(
        tester,
        const VerifyEmailScreen(email: 'asha@ishara.test'),
        mode: mode,
      );
      expect(find.text('Verify your email'), findsOneWidget);
      expect(find.textContaining('asha@ishara.test'), findsOneWidget);
      expect(_button('Verify'), findsOneWidget);
    });
  }

  testWidgets('Resend waits out the cooldown, then sends a new code', (
    tester,
  ) async {
    await pumpAuthScreen(
      tester,
      const VerifyEmailScreen(email: 'asha@ishara.test'),
    );
    const wait = VerifyEmailScreen.resendCooldown;
    expect(_button('Resend code in ${wait.inSeconds}s'), findsOneWidget);
    expect(_enabled(tester, 'Resend code in ${wait.inSeconds}s'), isFalse);

    await tester.pump(wait);
    expect(_enabled(tester, 'Resend code'), isTrue);

    await tester.ensureVisible(_button('Resend code'));
    await tester.tap(_button('Resend code'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('New code sent'), findsOneWidget);
    expect(find.textContaining('Resend code in'), findsOneWidget);
    // Let the cooldown timer finish so the test ends with no timers.
    await tester.pump(wait);
  });

  testWidgets('a wrong code shows under the field', (tester) async {
    await pumpAuthScreen(
      tester,
      const VerifyEmailScreen(email: 'asha@ishara.test'),
    );
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(IsharaTextField, 'Verification code'),
        matching: find.byType(TextField),
      ),
      '000000',
    );
    await tester.tap(_button('Verify'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('That code is invalid or has expired.'), findsOneWidget);
    await tester.pump(VerifyEmailScreen.resendCooldown);
  });
}
