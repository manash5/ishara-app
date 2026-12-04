import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../recognition/data/camera_permission_service.dart';
import '../providers/onboarding_choices_provider.dart';
import '../providers/onboarding_completion_provider.dart';
import '../widgets/onboarding_bar.dart';
import '../widgets/privacy_point.dart';

/// Figma "08 Camera permission" (9:359): step 3 of 3. A teal
/// [HeroBackdrop] header with a [ContentPanel] explaining camera privacy.
///
/// "Allow camera" asks the OS ([CameraPermissionService]). Granted → the
/// setup check; refused → a note and "Try again"; refused for good → "Open
/// settings". Already granted → "Continue". "Not now" skips the setup check
/// and finishes onboarding (`POST /me/onboarding`; camera exercises can be
/// skipped).
class CameraPermissionScreen extends ConsumerStatefulWidget {
  const CameraPermissionScreen({super.key});

  @override
  ConsumerState<CameraPermissionScreen> createState() =>
      _CameraPermissionScreenState();
}

class _CameraPermissionScreenState
    extends ConsumerState<CameraPermissionScreen> {
  // Figma `heroContent` 55:3717 / `badge` 55:3718 (badge shared with Ranks).
  static const double _badgeSize = IsharaSizes.heroBadge;
  static const double _badgeIcon = IsharaSizes.heroBadgeIcon;
  static const double _heroBottomPadding = 44;
  static const double _heroSubtitleOpacity = IsharaSizes.heroCaptionOpacity;

  /// Null until the first status check (and before any refusal).
  CameraPermission? _permission;
  bool _asked = false;
  bool _busy = false;

  CameraPermissionService get _service =>
      ref.read(cameraPermissionServiceProvider);

  @override
  void initState() {
    super.initState();
    _service.status().then((p) {
      if (mounted) setState(() => _permission = p);
    });
  }

  Future<void> _allow() async {
    setState(() => _busy = true);
    final service = _service;
    var permission = _permission;
    if (permission == CameraPermission.permanentlyDenied) {
      await service.openSettings();
      permission = await service.status();
    } else if (permission != CameraPermission.granted) {
      permission = await service.request();
    }
    if (!mounted) return;
    setState(() {
      _permission = permission;
      _asked = true;
      _busy = false;
    });
    if (permission == CameraPermission.granted) {
      ref.read(onboardingChoicesProvider.notifier).setCameraAllowed(true);
      await const CameraCheckRoute().push<void>(context);
    }
  }

  String get _allowLabel => switch (_permission) {
    CameraPermission.granted => 'Continue',
    CameraPermission.permanentlyDenied when _asked => 'Open settings',
    CameraPermission.denied when _asked => 'Try again',
    _ => 'Allow camera',
  };

  /// Why the camera isn't on yet, after the learner was asked.
  String? get _note => !_asked
      ? null
      : switch (_permission) {
          CameraPermission.denied =>
            'Ishara can’t use the camera yet. Allow it to get feedback on '
                'your signs — or tap Not now and skip camera exercises.',
          CameraPermission.permanentlyDenied =>
            'The camera is turned off for Ishara. Turn it on in your '
                'phone’s settings, or tap Not now and skip camera exercises.',
          _ => null,
        };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.textStyles;
    final navigator = Navigator.of(context);
    final saving = ref.watch(onboardingCompletionProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: c.bgSurface,
        body: Stack(
          children: [
            const Positioned.fill(child: HeroBackdrop()),
            CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SafeArea(
                        bottom: false,
                        child: OnboardingBar(
                          step: 3,
                          onHero: true,
                          onBack: navigator.canPop() ? navigator.pop : null,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          IsharaSpacing.screenMargin,
                          IsharaSpacing.s4,
                          IsharaSpacing.screenMargin,
                          _heroBottomPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ExcludeSemantics(
                              child: Container(
                                width: _badgeSize,
                                height: _badgeSize,
                                decoration: BoxDecoration(
                                  color: c.funLime,
                                  borderRadius: IsharaRadius.brLg,
                                ),
                                child: Icon(
                                  IsharaIcons.camera,
                                  size: _badgeIcon,
                                  color: c.funTealHero,
                                ),
                              ),
                            ),
                            const SizedBox(height: IsharaSpacing.s5),
                            Semantics(
                              header: true,
                              child: Text(
                                'Let Ishara see your hands',
                                style: s.headlineSmall.copyWith(
                                  color: c.staticWhite,
                                ),
                              ),
                            ),
                            const SizedBox(height: IsharaSpacing.s2),
                            Text(
                              'The camera checks your signs and gives '
                              'instant feedback.',
                              style: s.bodyMedium.copyWith(
                                color: c.staticWhite.withValues(
                                  alpha: _heroSubtitleOpacity,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ContentPanel(
                          children: [
                            const SectionHeader(title: 'Your privacy'),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                PrivacyPoint(
                                  icon: IsharaIcons.shieldCheck,
                                  text:
                                      'Processed on your phone — video never '
                                      'leaves it',
                                ),
                                SizedBox(height: IsharaSpacing.listGap),
                                PrivacyPoint(
                                  icon: IsharaIcons.hand,
                                  text: 'Only 21 points on each hand are read',
                                ),
                                SizedBox(height: IsharaSpacing.listGap),
                                PrivacyPoint(
                                  icon: IsharaIcons.cameraOff,
                                  text: 'Skip camera exercises anytime',
                                ),
                              ],
                            ),
                            const Spacer(),
                            if (_note case final note?)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: IsharaSpacing.s3,
                                ),
                                child: Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    note,
                                    key: const Key('camera-permission-note'),
                                    style: s.bodyMedium.copyWith(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                IsharaButton(
                                  label: _allowLabel,
                                  onPressed: _busy ? null : _allow,
                                ),
                                const SizedBox(height: IsharaSpacing.s2),
                                IsharaButton(
                                  label: saving ? 'Saving…' : 'Not now',
                                  variant: IsharaButtonVariant.text,
                                  onPressed: saving
                                      ? null
                                      : () async {
                                          ref
                                              .read(
                                                onboardingChoicesProvider
                                                    .notifier,
                                              )
                                              .setCameraAllowed(false);
                                          final failure = await ref
                                              .read(
                                                onboardingCompletionProvider
                                                    .notifier,
                                              )
                                              .complete();
                                          if (failure != null &&
                                              context.mounted) {
                                            IsharaSnackbar.show(
                                              context,
                                              message: failure.message,
                                            );
                                          }
                                        },
                                ),
                                SizedBox(
                                  height: MediaQuery.paddingOf(context).bottom,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
