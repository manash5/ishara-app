// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $splashRoute,
  $welcomeRoute,
  $signUpRoute,
  $logInRoute,
  $forgotPasswordRoute,
  $verifyEmailRoute,
  $dailyGoalRoute,
  $dominantHandRoute,
  $cameraPermissionRoute,
  $cameraCheckRoute,
  $appShellRoute,
  $settingsRoute,
  $creditsRoute,
  $practiceRoute,
  $lessonRoute,
  $lessonCompleteRoute,
  $streakRoute,
  $outOfHeartsRoute,
  $galleryRoute,
];

RouteBase get $splashRoute => GoRouteData.$route(
  path: '/splash',
  hasOverriddenOnExit: false,
  factory: $SplashRoute._fromState,
);

mixin $SplashRoute on GoRouteData {
  static SplashRoute _fromState(GoRouterState state) => const SplashRoute();

  @override
  String get location => GoRouteData.$location('/splash');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $welcomeRoute => GoRouteData.$route(
  path: '/welcome',
  hasOverriddenOnExit: false,
  factory: $WelcomeRoute._fromState,
);

mixin $WelcomeRoute on GoRouteData {
  static WelcomeRoute _fromState(GoRouterState state) => const WelcomeRoute();

  @override
  String get location => GoRouteData.$location('/welcome');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $signUpRoute => GoRouteData.$route(
  path: '/sign-up',
  hasOverriddenOnExit: false,
  factory: $SignUpRoute._fromState,
);

mixin $SignUpRoute on GoRouteData {
  static SignUpRoute _fromState(GoRouterState state) => const SignUpRoute();

  @override
  String get location => GoRouteData.$location('/sign-up');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $logInRoute => GoRouteData.$route(
  path: '/log-in',
  hasOverriddenOnExit: false,
  factory: $LogInRoute._fromState,
);

mixin $LogInRoute on GoRouteData {
  static LogInRoute _fromState(GoRouterState state) => const LogInRoute();

  @override
  String get location => GoRouteData.$location('/log-in');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $forgotPasswordRoute => GoRouteData.$route(
  path: '/forgot-password',
  hasOverriddenOnExit: false,
  factory: $ForgotPasswordRoute._fromState,
);

mixin $ForgotPasswordRoute on GoRouteData {
  static ForgotPasswordRoute _fromState(GoRouterState state) =>
      const ForgotPasswordRoute();

  @override
  String get location => GoRouteData.$location('/forgot-password');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $verifyEmailRoute => GoRouteData.$route(
  path: '/verify-email',
  hasOverriddenOnExit: false,
  factory: $VerifyEmailRoute._fromState,
);

mixin $VerifyEmailRoute on GoRouteData {
  static VerifyEmailRoute _fromState(GoRouterState state) =>
      VerifyEmailRoute(email: state.uri.queryParameters['email']!);

  VerifyEmailRoute get _self => this as VerifyEmailRoute;

  @override
  String get location => GoRouteData.$location(
    '/verify-email',
    queryParams: {'email': _self.email},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $dailyGoalRoute => GoRouteData.$route(
  path: '/onboarding/daily-goal',
  hasOverriddenOnExit: false,
  factory: $DailyGoalRoute._fromState,
);

mixin $DailyGoalRoute on GoRouteData {
  static DailyGoalRoute _fromState(GoRouterState state) =>
      const DailyGoalRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/daily-goal');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $dominantHandRoute => GoRouteData.$route(
  path: '/onboarding/hand',
  hasOverriddenOnExit: false,
  factory: $DominantHandRoute._fromState,
);

mixin $DominantHandRoute on GoRouteData {
  static DominantHandRoute _fromState(GoRouterState state) =>
      const DominantHandRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/hand');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $cameraPermissionRoute => GoRouteData.$route(
  path: '/onboarding/camera-permission',
  hasOverriddenOnExit: false,
  factory: $CameraPermissionRoute._fromState,
);

mixin $CameraPermissionRoute on GoRouteData {
  static CameraPermissionRoute _fromState(GoRouterState state) =>
      const CameraPermissionRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/camera-permission');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $cameraCheckRoute => GoRouteData.$route(
  path: '/onboarding/camera-check',
  hasOverriddenOnExit: false,
  factory: $CameraCheckRoute._fromState,
);

mixin $CameraCheckRoute on GoRouteData {
  static CameraCheckRoute _fromState(GoRouterState state) =>
      const CameraCheckRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/camera-check');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $appShellRoute => StatefulShellRouteData.$route(
  factory: $AppShellRouteExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/learn',
          hasOverriddenOnExit: false,
          factory: $LearnRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/dictionary',
          hasOverriddenOnExit: false,
          factory: $DictionaryRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: ':slug',
              hasOverriddenOnExit: false,
              factory: $SignDetailRoute._fromState,
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/ranks',
          hasOverriddenOnExit: false,
          factory: $RanksRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/profile',
          hasOverriddenOnExit: false,
          factory: $ProfileRoute._fromState,
        ),
      ],
    ),
  ],
);

extension $AppShellRouteExtension on AppShellRoute {
  static AppShellRoute _fromState(GoRouterState state) => const AppShellRoute();
}

mixin $LearnRoute on GoRouteData {
  static LearnRoute _fromState(GoRouterState state) => const LearnRoute();

  @override
  String get location => GoRouteData.$location('/learn');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DictionaryRoute on GoRouteData {
  static DictionaryRoute _fromState(GoRouterState state) =>
      const DictionaryRoute();

  @override
  String get location => GoRouteData.$location('/dictionary');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SignDetailRoute on GoRouteData {
  static SignDetailRoute _fromState(GoRouterState state) =>
      SignDetailRoute(slug: state.pathParameters['slug']!);

  SignDetailRoute get _self => this as SignDetailRoute;

  @override
  String get location =>
      GoRouteData.$location('/dictionary/${Uri.encodeComponent(_self.slug)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $RanksRoute on GoRouteData {
  static RanksRoute _fromState(GoRouterState state) => const RanksRoute();

  @override
  String get location => GoRouteData.$location('/ranks');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProfileRoute on GoRouteData {
  static ProfileRoute _fromState(GoRouterState state) => const ProfileRoute();

  @override
  String get location => GoRouteData.$location('/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $settingsRoute => GoRouteData.$route(
  path: '/settings',
  hasOverriddenOnExit: false,
  parentNavigatorKey: SettingsRoute.$parentNavigatorKey,
  factory: $SettingsRoute._fromState,
);

mixin $SettingsRoute on GoRouteData {
  static SettingsRoute _fromState(GoRouterState state) => const SettingsRoute();

  @override
  String get location => GoRouteData.$location('/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $creditsRoute => GoRouteData.$route(
  path: '/settings/credits',
  hasOverriddenOnExit: false,
  parentNavigatorKey: CreditsRoute.$parentNavigatorKey,
  factory: $CreditsRoute._fromState,
);

mixin $CreditsRoute on GoRouteData {
  static CreditsRoute _fromState(GoRouterState state) => const CreditsRoute();

  @override
  String get location => GoRouteData.$location('/settings/credits');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $practiceRoute => GoRouteData.$route(
  path: '/practice',
  hasOverriddenOnExit: false,
  parentNavigatorKey: PracticeRoute.$parentNavigatorKey,
  factory: $PracticeRoute._fromState,
);

mixin $PracticeRoute on GoRouteData {
  static PracticeRoute _fromState(GoRouterState state) => const PracticeRoute();

  @override
  String get location => GoRouteData.$location('/practice');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $lessonRoute => GoRouteData.$route(
  path: '/lesson/:lessonId',
  hasOverriddenOnExit: false,
  parentNavigatorKey: LessonRoute.$parentNavigatorKey,
  factory: $LessonRoute._fromState,
);

mixin $LessonRoute on GoRouteData {
  static LessonRoute _fromState(GoRouterState state) =>
      LessonRoute(lessonId: state.pathParameters['lessonId']!);

  LessonRoute get _self => this as LessonRoute;

  @override
  String get location =>
      GoRouteData.$location('/lesson/${Uri.encodeComponent(_self.lessonId)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $lessonCompleteRoute => GoRouteData.$route(
  path: '/lesson/:lessonId/complete',
  hasOverriddenOnExit: false,
  parentNavigatorKey: LessonCompleteRoute.$parentNavigatorKey,
  factory: $LessonCompleteRoute._fromState,
);

mixin $LessonCompleteRoute on GoRouteData {
  static LessonCompleteRoute _fromState(GoRouterState state) =>
      LessonCompleteRoute(lessonId: state.pathParameters['lessonId']!);

  LessonCompleteRoute get _self => this as LessonCompleteRoute;

  @override
  String get location => GoRouteData.$location(
    '/lesson/${Uri.encodeComponent(_self.lessonId)}/complete',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $streakRoute => GoRouteData.$route(
  path: '/streak',
  hasOverriddenOnExit: false,
  parentNavigatorKey: StreakRoute.$parentNavigatorKey,
  factory: $StreakRoute._fromState,
);

mixin $StreakRoute on GoRouteData {
  static StreakRoute _fromState(GoRouterState state) => const StreakRoute();

  @override
  String get location => GoRouteData.$location('/streak');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $outOfHeartsRoute => GoRouteData.$route(
  path: '/out-of-hearts',
  hasOverriddenOnExit: false,
  parentNavigatorKey: OutOfHeartsRoute.$parentNavigatorKey,
  factory: $OutOfHeartsRoute._fromState,
);

mixin $OutOfHeartsRoute on GoRouteData {
  static OutOfHeartsRoute _fromState(GoRouterState state) =>
      const OutOfHeartsRoute();

  @override
  String get location => GoRouteData.$location('/out-of-hearts');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $galleryRoute => GoRouteData.$route(
  path: '/gallery',
  hasOverriddenOnExit: false,
  parentNavigatorKey: GalleryRoute.$parentNavigatorKey,
  factory: $GalleryRoute._fromState,
);

mixin $GalleryRoute on GoRouteData {
  static GalleryRoute _fromState(GoRouterState state) => const GalleryRoute();

  @override
  String get location => GoRouteData.$location('/gallery');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
