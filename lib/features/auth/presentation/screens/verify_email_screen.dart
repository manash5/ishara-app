import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/connectivity/is_online.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/auth_form_providers.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/reset_link_sent_notice.dart';

/// Verify your email: the 6-digit code from the sign-up email
/// (`POST /auth/verify-email`). Success signs the learner in and the router
/// redirect moves on to onboarding. "Resend code" emails another one
/// (`POST /auth/resend-verification`), at most once per [resendCooldown].
///
/// Built from the same shared auth fields as Forgot password.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, required this.email});

  /// Where the code went.
  final String email;

  static const offlineMessage =
      'You’re offline. Verifying your email needs an internet connection.';

  static const codeLength = 6;

  /// Wait between "Resend code" taps (the API rate-limits code emails).
  static const resendCooldown = Duration(seconds: 30);

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _code = TextEditingController();
  Timer? _ticker;
  int _cooldownLeft = 0;

  @override
  void initState() {
    super.initState();
    // A code was just sent (sign-up, or the log-in that sent us here).
    _startCooldown();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _ticker?.cancel();
    setState(
      () => _cooldownLeft = VerifyEmailScreen.resendCooldown.inSeconds,
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _cooldownLeft--);
      if (_cooldownLeft <= 0) t.cancel();
    });
  }

  void _verify() {
    FocusScope.of(context).unfocus();
    ref
        .read(emailVerificationFormProvider.notifier)
        .verify(email: widget.email, code: _code.text);
  }

  Future<void> _resend() async {
    await ref.read(emailVerificationFormProvider.notifier).resend(widget.email);
    if (mounted && ref.read(emailVerificationFormProvider).resent) {
      _startCooldown();
    }
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      const LogInRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(emailVerificationFormProvider);
    final form = state.form;
    final offline = ref.watch(isOnlineProvider).value == false;
    final cooling = _cooldownLeft > 0;
    return AuthFormScaffold(
      offlineMessage: offline ? VerifyEmailScreen.offlineMessage : null,
      title: 'Verify your email',
      subtitle:
          'We sent a 6-digit code to ${widget.email}. Enter it to finish '
          'creating your account.',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IsharaButton(
            label: form.pending == AuthSubmit.verify ? 'Verifying…' : 'Verify',
            onPressed: form.busy || offline ? null : _verify,
          ),
          const SizedBox(height: IsharaSpacing.s3),
          IsharaButton(
            label: form.pending == AuthSubmit.sendCode
                ? 'Sending…'
                : cooling
                ? 'Resend code in ${_cooldownLeft}s'
                : 'Resend code',
            variant: IsharaButtonVariant.outlined,
            onPressed: form.busy || offline || cooling ? null : _resend,
          ),
          const SizedBox(height: IsharaSpacing.s3),
          IsharaButton(
            label: 'Back',
            variant: IsharaButtonVariant.text,
            onPressed: _back,
          ),
        ],
      ),
      children: [
        if (state.resent)
          const ResetLinkSentNotice(
            message: 'New code sent. Check your inbox (and spam folder).',
          ),
        AuthFields(
          children: [
            IsharaTextField(
              label: 'Verification code',
              hint: '6-digit code',
              controller: _code,
              enabled: !form.busy,
              errorText: form.errorFor(AuthField.code),
              prefixIcon: IsharaIcons.lock,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(VerifyEmailScreen.codeLength),
              ],
              onSubmitted: (_) => _verify(),
            ),
          ],
        ),
      ],
    );
  }
}
