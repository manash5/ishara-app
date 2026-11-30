import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Shown instead of unverified sign text (CLAUDE.md content rule).
const signTextPendingVerification =
    'Description pending verification against the NDFN NSL dictionary.';

/// Shown instead of unverified step-by-step instructions.
const signStepsPendingVerification =
    'Step-by-step instructions pending verification against the NDFN NSL '
    'dictionary.';

// TODO(tokens): Figma's 24dp step-number circle has no IsharaSizes token.
const double _stepBadge = 24;

/// Label of the chip on signs whose text isn't checked against the NDFN
/// dictionary yet (`verification == placeholder`).
const unverifiedChipLabel = 'Unverified';

/// Figma `meaning` (12:1162): the letter's glyph (letters only), headline +
/// chips (category, "Unverified"), then the description.
class SignMeaningSection extends StatelessWidget {
  const SignMeaningSection({
    super.key,
    required this.name,
    required this.categoryLabel,
    required this.meaning,
    this.glyph,
    this.unverified = false,
  });

  final String name;
  final String categoryLabel;
  final String? meaning;

  /// The Devanagari letter, shown large in Anek Devanagari.
  final String? glyph;

  /// Shows the "Unverified" chip.
  final bool unverified;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.textStyles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (glyph case final g?)
          Text(
            g,
            semanticsLabel: 'Letter $g',
            style: s.glyph.copyWith(color: c.textPrimary),
          ),
        Wrap(
          spacing: IsharaSpacing.s2,
          runSpacing: IsharaSpacing.s1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                name,
                style: s.headlineSmall.copyWith(color: c.textPrimary),
              ),
            ),
            IsharaChip(label: categoryLabel, tone: IsharaChipTone.neutral),
            if (unverified)
              const IsharaChip(
                label: unverifiedChipLabel,
                tone: IsharaChipTone.accent,
              ),
          ],
        ),
        const SizedBox(height: IsharaSpacing.s2),
        Text(
          meaning ?? signTextPendingVerification,
          style: s.bodyMedium.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Figma `howTo` (12:1170): "How to sign" + numbered steps.
class SignHowToSection extends StatelessWidget {
  const SignHowToSection({super.key, required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.textStyles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'How to sign',
            style: s.titleMedium.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: IsharaSpacing.s3),
        if (steps.isEmpty)
          Text(
            signStepsPendingVerification,
            style: s.bodyMedium.copyWith(color: c.textSecondary),
          ),
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(height: IsharaSpacing.s3),
          Semantics(
            label: 'Step ${i + 1}: ${steps[i]}',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: _stepBadge,
                  height: _stepBadge,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.bgSurfaceMuted,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: s.labelMedium.copyWith(color: c.textSecondary),
                  ),
                ),
                const SizedBox(width: IsharaSpacing.s3),
                Expanded(
                  child: Text(
                    steps[i],
                    style: s.bodyMedium.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Where the sign media comes from (e.g. the NSL23 dataset credit, CC BY 4.0).
class SignAttribution extends StatelessWidget {
  const SignAttribution({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.textStyles;
    return Semantics(
      label: 'Credit. $text',
      excludeSemantics: true,
      child: Text(text, style: s.bodySmall.copyWith(color: c.textSecondary)),
    );
  }
}
