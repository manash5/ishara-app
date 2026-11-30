import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Credit for the NSL23 dataset (CC BY 4.0 requires it in the app).
const nsl23Credit =
    'Letter videos and hand animations are based on the NSL23 dataset – '
    'Sunuwar, J., Borah, S. & Kharga, A. (2024), Data in Brief 53:110080, '
    'doi:10.1016/j.dib.2024.110080, licensed CC BY 4.0.';

/// Settings → Credits: full-screen like "17 Settings", built from its
/// widgets (top app bar, `SettingsGroup`-style section on the canvas).
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.textStyles;
    return Scaffold(
      backgroundColor: c.bgCanvas,
      appBar: IsharaTopAppBar(
        title: 'Credits',
        onLeading: () => Navigator.of(context).maybePop(),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            IsharaSpacing.screenMargin,
            IsharaSpacing.s2,
            IsharaSpacing.screenMargin,
            IsharaSpacing.s4,
          ),
          children: [
            const SectionHeader(title: 'Sign media'),
            const SizedBox(height: IsharaSpacing.s3),
            Container(
              padding: const EdgeInsets.all(IsharaSpacing.cardPadding),
              decoration: BoxDecoration(
                color: c.bgSurface,
                borderRadius: IsharaRadius.brLg,
              ),
              child: Text(
                nsl23Credit,
                style: s.bodyMedium.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
