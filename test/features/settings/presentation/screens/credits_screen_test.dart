import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/router/app_routes.dart';
import 'package:ishara_app/core/widgets/widgets.dart';
import 'package:ishara_app/features/settings/presentation/screens/credits_screen.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_themed.dart';

void main() {
  const exact =
      'Letter videos and hand animations are based on the NSL23 dataset – '
      'Sunuwar, J., Borah, S. & Kharga, A. (2024), Data in Brief 53:110080, '
      'doi:10.1016/j.dib.2024.110080, licensed CC BY 4.0.';

  for (final mode in themeModes) {
    testWidgets('shows the NSL23 credit ($mode)', (tester) async {
      await pumpThemed(tester, const CreditsScreen(), mode: mode);
      final c = tokensFor(mode);

      expect(nsl23Credit, exact);
      expect(find.text('Credits'), findsOneWidget);
      expect(find.text(exact), findsOneWidget);
      expect(textColor(tester, exact), c.textPrimary);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Settings → Credits opens it; back returns', (tester) async {
    await pumpApp(
      tester,
      loggedIn: true,
      onboardingDone: true,
      location: const SettingsRoute().location,
    );
    final credits = find.widgetWithText(SettingsTile, 'Credits');
    await tester.ensureVisible(credits);
    await tester.tap(credits);
    await tester.pumpAndSettle();

    expect(find.byType(CreditsScreen), findsOneWidget);
    expect(find.text(exact), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(CreditsScreen), findsNothing);
  });
}
