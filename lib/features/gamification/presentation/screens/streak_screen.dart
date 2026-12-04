import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/entities/game_stats.dart';
import '../providers/streak_provider.dart';
import '../widgets/week_streak_row.dart';

/// Figma "27 Streak" (Light 15:2665 · Dark 60:7125): shown after a lesson
/// that extended the streak. Hero: the flame badge and the count over "day
/// streak", centred, with Danu celebrating at the right edge, feet on the
/// panel.
/// Flame pop, day count-up and a short confetti burst, with a medium haptic.
/// Continue → Learn.
class StreakScreen extends ConsumerStatefulWidget {
  /// The line under the stats: what keeps the streak alive. A missed day
  /// breaks it (no streak freezes).
  static String adviceFor(StreakStats streak) => streak.practisedToday
      ? 'Practise tomorrow to keep it going. Miss a day and it starts again '
            'from zero.'
      : streak.days > 0
      ? 'Complete a lesson today to keep your ${streak.days}-day streak.'
      : 'Start a new streak today: complete one lesson.';

  const StreakScreen({super.key});

  @override
  ConsumerState<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends ConsumerState<StreakScreen> {
  @override
  void initState() {
    super.initState();
    IsharaFeedback.streak();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.textStyles;
    final value = ref.watch(streakSummaryProvider);
    final streak = value.value;
    if (streak == null) {
      return Scaffold(
        backgroundColor: c.bgSurface,
        body: LoadStateView(
          error: value.error,
          errorTitle: 'Couldn’t load your streak',
          onRetry: () => ref.invalidate(userProfileProvider),
          loadingLabel: 'Loading your streak',
        ),
      );
    }
    return ResultsScaffold(
      // 26's hero, a little lower to clear the backdrop circles: flame and
      // the count over "day streak", centred in the space left of Danu
      // (so his wings never cross the text); Danu cheering at the right
      // edge. Less teal below than 26, so Danu sits beside the text with
      // its feet just on the panel.
      heroPadding: const EdgeInsets.fromLTRB(
        IsharaSpacing.screenMargin,
        IsharaSizes.resultHeroTop + IsharaSpacing.s4,
        IsharaSpacing.screenMargin + IsharaSizes.streakMascot,
        IsharaSizes.streakHeroBottom,
      ),
      backdrop: HeroBackdropLayout.results,
      danu: const ResultsDanu(
        size: IsharaSizes.streakMascot,
        pose: DanuPose.celebrate,
      ),
      danuRise: IsharaSizes.streakMascot - IsharaSizes.streakMascotDip,
      hero: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PopIn(
            child: Container(
              width: IsharaSizes.resultBadge,
              height: IsharaSizes.resultBadge,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.funTealHeroLip,
                shape: BoxShape.circle,
              ),
              child: IsharaFilledIcon(
                IsharaFilledIconKind.flame,
                size: IsharaSizes.resultBadgeIcon,
                color: c.funGold,
              ),
            ),
          ),
          const SizedBox(width: IsharaSpacing.s4),
          Flexible(
            child: Semantics(
              header: true,
              label: '${streak.days} day streak',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CountUp(
                    value: streak.days,
                    builder: (_, days) => Text(
                      '$days',
                      style: s.displaySmall.copyWith(
                        fontSize: IsharaSizes.streakNumber,
                        height:
                            IsharaSizes.streakNumberLine /
                            IsharaSizes.streakNumber,
                        color: c.staticWhite,
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: IsharaSizes.heroCaptionOpacity,
                    child: Text(
                      'day streak',
                      style: s.titleLarge.copyWith(color: c.staticWhite),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      onContinue: () => const LearnRoute().go(context),
      children: [
        const SectionHeader(title: 'This week'),
        WeekStreakRow(
          practised: streak.practisedDays,
          todayIndex: streak.todayIndex,
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatCard(
                  value: '${streak.longestDays}',
                  caption: 'Longest streak',
                  kind: IsharaFilledIconKind.star,
                  tint: StatCardTint.peach,
                ),
              ),
              const SizedBox(width: IsharaSpacing.s3),
              Expanded(
                child: StatCard(
                  value: streak.practisedToday ? 'Done' : 'Not yet',
                  caption: 'Lesson today',
                  kind: IsharaFilledIconKind.zap,
                  tint: StatCardTint.mint,
                ),
              ),
            ],
          ),
        ),
        Text(
          StreakScreen.adviceFor(streak),
          style: s.bodyMedium.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}
