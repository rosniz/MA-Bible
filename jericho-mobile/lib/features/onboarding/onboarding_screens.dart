import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/dawn_scene.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import 'onboarding_state.dart';

/// Logo : la muraille de Jéricho et le nom de l'app.
class JerichoLogo extends StatelessWidget {
  const JerichoLogo({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      JerichoMark(size: size * 1.6),
      SizedBox(width: size * 0.35),
      Text(L10n.of(context).appName, style: fraunces(size)),
    ],
  );
}

/// La marque seule : le soleil qui se lève derrière la muraille brisée.
class JerichoMark extends StatelessWidget {
  const JerichoMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      'assets/brand/mark_transparent_512.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
    ),
  );
}

// ── 1. Accueil ───────────────────────────────────────────────────────────────

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Scaffold(
      body: _HorizonBackdrop(
        height: 150,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const JerichoLogo(),
                const Spacer(),
                const Center(child: JerichoMark(size: 220)),
                const SizedBox(height: 40),
                Text(l10n.welcomeTagline, style: fraunces(36, height: 1.1)),
                const SizedBox(height: 14),
                Text(l10n.welcomeBody, style: inter(16, height: 1.5, color: JColors.textMuted)),
                const Spacer(),
                FilledButton(onPressed: () => context.push('/welcome/profile'), child: Text(l10n.start)),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => context.push('/welcome/account?mode=login'),
                    style: TextButton.styleFrom(minimumSize: const Size(44, 48)),
                    child: Text(
                      l10n.haveAccount,
                      style: inter(15, weight: FontWeight.w500, color: JColors.amber),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── 2. Profil ────────────────────────────────────────────────────────────────

class ProfileStepScreen extends ConsumerStatefulWidget {
  const ProfileStepScreen({super.key, this.editMode = false});

  /// Ouvert depuis « Moi » : on revient en arrière au lieu de continuer l'accueil.
  final bool editMode;

  @override
  ConsumerState<ProfileStepScreen> createState() => _ProfileStepScreenState();
}

class _ProfileStepScreenState extends ConsumerState<ProfileStepScreen> {
  late UserProfile _selected = ref.read(userProfileProvider) ?? UserProfile.adult;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final options = [
      (UserProfile.child, l10n.profileChild, l10n.profileChildDetail),
      (UserProfile.youth, l10n.profileYouth, l10n.profileYouthDetail),
      (UserProfile.adult, l10n.profileAdult, l10n.profileAdultDetail),
      (UserProfile.family, l10n.profileFamily, l10n.profileFamilyDetail),
      (UserProfile.ministry, l10n.profileMinistry, l10n.profileMinistryDetail),
    ];

    return _StepScaffold(
      step: widget.editMode ? null : 1,
      title: l10n.profileTitle,
      body: l10n.profileBody,
      footer: FilledButton(
        onPressed: () {
          ref.read(userProfileProvider.notifier).choose(_selected);
          widget.editMode ? context.pop() : context.push('/welcome/account');
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(widget.editMode ? l10n.save : l10n.continueLabel),
            if (!widget.editMode) ...[const SizedBox(width: 10), const Icon(Icons.arrow_forward_rounded)],
          ],
        ),
      ),
      child: RadioGroup<UserProfile>(
        groupValue: _selected,
        onChanged: (v) => setState(() => _selected = v ?? _selected),
        child: Column(
          children: [
            for (final (value, title, detail) in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ChoiceTile(
                  avatar: 'assets/illustrations/avatar_${value.name}.webp',
                  title: title,
                  detail: detail,
                  selected: value == _selected,
                  radio: Radio<UserProfile>(value: value),
                  onTap: () => setState(() => _selected = value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.avatar,
    required this.title,
    required this.detail,
    required this.selected,
    required this.radio,
    required this.onTap,
  });

  final String avatar;
  final String title;
  final String detail;
  final bool selected;
  final Widget radio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? JColors.amberSurface : JColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: selected ? JColors.amber : JColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(avatar, width: 68, height: 68, fit: BoxFit.cover, excludeFromSemantics: true),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: fraunces(18, weight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(detail, style: inter(13, color: JColors.textMuted, height: 1.35)),
                ],
              ),
            ),
            radio,
          ],
        ),
      ),
    ),
  );
}

// ── 3. Compte (création ou connexion) ────────────────────────────────────────

class AccountStepScreen extends ConsumerStatefulWidget {
  const AccountStepScreen({super.key, this.loginMode = false});

  final bool loginMode;

  @override
  ConsumerState<AccountStepScreen> createState() => _AccountStepScreenState();
}

class _AccountStepScreenState extends ConsumerState<AccountStepScreen> {
  final _form = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _login = widget.loginMode;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _firstName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _finish() {
    if (ref.read(onboardingDoneProvider)) {
      context.pop(); // ouvert depuis « Moi »
    } else {
      ref.read(onboardingDoneProvider.notifier).complete();
      context.go('/today');
    }
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = ref.read(authControllerProvider.notifier);
    try {
      if (_login) {
        await auth.login(email: _email.text, password: _password.text);
      } else {
        await auth.register(firstName: _firstName.text, email: _email.text, password: _password.text);
      }
      if (mounted) _finish();
    } on AuthException catch (e) {
      if (!mounted) return;
      final l10n = L10n.of(context);
      setState(() => _error = e.isNetwork ? l10n.networkError : (e.message ?? l10n.errorGeneric));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    final l10n = L10n.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final signedIn = await ref.read(authControllerProvider.notifier).signInWithGoogle();
      if (signedIn && mounted) _finish();
    } on GoogleSignInUnavailable {
      if (mounted) setState(() => _error = l10n.googleUnavailable);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.isNetwork ? l10n.networkError : (e.message ?? l10n.errorGeneric));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final fromWelcome = !ref.watch(onboardingDoneProvider) && !_login;

    return _StepScaffold(
      step: fromWelcome ? 2 : null,
      title: _login ? l10n.loginTitle : l10n.accountTitle,
      body: _login ? l10n.loginBody : l10n.accountBody,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: JColors.onAmber),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_login ? l10n.login : l10n.createAccount),
                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_forward_rounded),
                    ],
                  ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _login = !_login;
                    _error = null;
                  }),
            style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
            child: _SplitLink(_login ? l10n.noAccountYet : l10n.alreadyAccount),
          ),
          TextButton(
            onPressed: _busy ? null : _finish,
            style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
            child: Text(l10n.skipAccount, style: inter(14, color: JColors.textMuted)),
          ),
        ],
      ),
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            children: [
              _GoogleButton(onPressed: _busy ? null : _google),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(l10n.orWithEmail, style: inter(13, color: JColors.textMuted)),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 14),
              if (!_login) ...[
                _Field(
                  controller: _firstName,
                  label: l10n.firstName,
                  icon: Icons.person_outline_rounded,
                  autofill: const [AutofillHints.givenName],
                  capitalization: TextCapitalization.words,
                  validator: (v) => (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
                ),
                const SizedBox(height: 12),
              ],
              _Field(
                controller: _email,
                label: l10n.email,
                icon: Icons.mail_outline_rounded,
                keyboard: TextInputType.emailAddress,
                autofill: const [AutofillHints.email],
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return l10n.fieldRequired;
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s) ? null : l10n.invalidEmail;
                },
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _password,
                label: l10n.password,
                icon: Icons.lock_outline_rounded,
                obscure: _obscure,
                onChanged: _login ? null : (_) => setState(() {}),
                autofill: [_login ? AutofillHints.password : AutofillHints.newPassword],
                action: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                suffix: IconButton(
                  tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                  icon: Icon(
                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: JColors.textMuted,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                validator: (v) {
                  final s = v ?? '';
                  if (s.isEmpty) return l10n.fieldRequired;
                  if (_login) return null;
                  if (s.length < 8) return l10n.passwordTooShort;
                  return RegExp(r'^\d+$').hasMatch(s) ? l10n.passwordNumeric : null;
                },
              ),
              if (_login)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => context.push('/welcome/forgot?email=${Uri.encodeQueryComponent(_email.text.trim())}'),
                    child: Text(
                      l10n.forgotPassword,
                      style: inter(14, weight: FontWeight.w600, color: JColors.amber),
                    ),
                  ),
                ),
              if (!_login) ...[
                const SizedBox(height: 12),
                _PasswordRule(label: l10n.pwRuleLength, ok: _password.text.length >= 8),
                _PasswordRule(
                  label: l10n.pwRuleNotNumeric,
                  ok: _password.text.isNotEmpty && !RegExp(r'^\d+$').hasMatch(_password.text),
                ),
                _PasswordRule(
                  label: l10n.pwRuleStrong,
                  ok: RegExp(r'\d').hasMatch(_password.text) && RegExp(r'[^A-Za-z0-9]').hasMatch(_password.text),
                  optional: true,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0x26F08A7E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0x66F08A7E)),
                  ),
                  child: Text(_error!, style: inter(14, color: const Color(0xFFF7B4AB), height: 1.4)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// « Continuer avec Google » : bouton clair et logo G, selon les règles de Google.
class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 52,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F1F1F),
        disabledBackgroundColor: Colors.white.withValues(alpha: 0.6),
        side: const BorderSide(color: Color(0xFF747775)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CustomPaint(size: Size.square(20), painter: _GoogleLogoPainter()),
          const SizedBox(width: 12),
          Text(
            L10n.of(context).continueWithGoogle,
            style: inter(15.5, weight: FontWeight.w600, color: const Color(0xFF1F1F1F)),
          ),
        ],
      ),
    ),
  );
}

/// Le « G » de Google en quatre couleurs.
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.2;
    final rect = Rect.fromCircle(center: Offset(s / 2, s / 2), radius: (s - stroke) / 2);
    Paint arc(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    const deg = 3.14159265 / 180;
    canvas
      ..drawArc(rect, -40 * deg, -100 * deg, false, arc(const Color(0xFFEA4335)))
      ..drawArc(rect, -140 * deg, -90 * deg, false, arc(const Color(0xFFFBBC05)))
      ..drawArc(rect, -230 * deg, -95 * deg, false, arc(const Color(0xFF34A853)))
      ..drawArc(rect, 35 * deg, -35 * deg, false, arc(const Color(0xFF4285F4)))
      ..drawRect(
        Rect.fromLTWH(s / 2, s / 2 - stroke / 2, s / 2 - stroke / 4, stroke),
        Paint()..color = const Color(0xFF4285F4),
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Mot de passe oublié : un code par e-mail, puis le nouveau mot de passe ──

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});

  final String email;

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _codeSent = false;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthException catch (e) {
      if (!mounted) return;
      final l10n = L10n.of(context);
      setState(() => _error = e.isNetwork ? l10n.networkError : (e.message ?? l10n.errorGeneric));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() async {
    if (!_form.currentState!.validate()) return;
    final language = Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'fr';
    final messenger = ScaffoldMessenger.of(context);
    final sent = L10n.of(context).codeSent;
    await _run(() async {
      await ref.read(authControllerProvider.notifier).requestPasswordReset(_email.text, language: language);
      if (!mounted) return;
      setState(() => _codeSent = true);
      messenger.showSnackBar(SnackBar(content: Text(sent)));
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await _run(() async {
      await ref
          .read(authControllerProvider.notifier)
          .confirmPasswordReset(email: _email.text, code: _code.text, password: _password.text);
      if (!mounted) return;
      if (ref.read(onboardingDoneProvider)) {
        context.go('/me');
      } else {
        ref.read(onboardingDoneProvider.notifier).complete();
        context.go('/today');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final spinner = const SizedBox.square(
      dimension: 22,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: JColors.onAmber),
    );
    return _StepScaffold(
      title: _codeSent ? l10n.resetTitle : l10n.forgotTitle,
      body: _codeSent ? l10n.resetBody(_email.text.trim()) : l10n.forgotBody,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            onPressed: _busy ? null : (_codeSent ? _save : _sendCode),
            child: _busy ? spinner : Text(_codeSent ? l10n.savePasswordLogin : l10n.sendCode),
          ),
          if (_codeSent) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: _busy ? null : _sendCode,
                  child: Text(
                    l10n.resendCode,
                    style: inter(14, weight: FontWeight.w600, color: JColors.amber),
                  ),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _codeSent = false;
                          _error = null;
                        }),
                  child: Text(l10n.changeEmail, style: inter(14, color: JColors.textMuted)),
                ),
              ],
            ),
          ],
        ],
      ),
      child: Form(
        key: _form,
        child: Column(
          children: [
            if (!_codeSent)
              _Field(
                controller: _email,
                label: l10n.email,
                icon: Icons.mail_outline_rounded,
                keyboard: TextInputType.emailAddress,
                autofill: const [AutofillHints.email],
                action: TextInputAction.done,
                onSubmitted: (_) => _sendCode(),
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return l10n.fieldRequired;
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s) ? null : l10n.invalidEmail;
                },
              )
            else ...[
              _Field(
                controller: _code,
                label: l10n.resetCode,
                icon: Icons.pin_outlined,
                keyboard: TextInputType.number,
                autofill: const [AutofillHints.oneTimeCode],
                validator: (v) => RegExp(r'^\d{6}$').hasMatch((v ?? '').trim()) ? null : l10n.codeInvalid,
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _password,
                label: l10n.newPassword,
                icon: Icons.lock_outline_rounded,
                obscure: _obscure,
                autofill: const [AutofillHints.newPassword],
                action: TextInputAction.done,
                onSubmitted: (_) => _save(),
                onChanged: (_) => setState(() {}),
                suffix: IconButton(
                  tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                  icon: Icon(
                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: JColors.textMuted,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                validator: (v) {
                  final s = v ?? '';
                  if (s.length < 8) return l10n.passwordTooShort;
                  return RegExp(r'^\d+$').hasMatch(s) ? l10n.passwordNumeric : null;
                },
              ),
              const SizedBox(height: 12),
              _PasswordRule(label: l10n.pwRuleLength, ok: _password.text.length >= 8),
              _PasswordRule(
                label: l10n.pwRuleNotNumeric,
                ok: _password.text.isNotEmpty && !RegExp(r'^\d+$').hasMatch(_password.text),
              ),
            ],
            if (_error != null) ...[const SizedBox(height: 16), _ErrorBox(_error!)],
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0x26F08A7E),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0x66F08A7E)),
    ),
    child: Text(text, style: inter(14, color: const Color(0xFFF7B4AB), height: 1.4)),
  );
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.validator,
    this.keyboard,
    this.autofill,
    this.capitalization = TextCapitalization.none,
    this.obscure = false,
    this.icon,
    this.onChanged,
    this.suffix,
    this.action = TextInputAction.next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator;
  final TextInputType? keyboard;
  final Iterable<String>? autofill;
  final TextCapitalization capitalization;
  final bool obscure;
  final IconData? icon;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;
  final TextInputAction action;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboard,
      autofillHints: autofill,
      textCapitalization: capitalization,
      obscureText: obscure,
      autocorrect: !obscure && keyboard != TextInputType.emailAddress,
      textInputAction: action,
      onFieldSubmitted: onSubmitted,
      onChanged: onChanged,
      style: inter(16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: inter(15, color: JColors.textMuted),
        prefixIcon: icon == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(icon, color: JColors.textMuted),
              ),
        filled: true,
        fillColor: JColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        suffixIcon: suffix,
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: JColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: JColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: JColors.amber),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: Color(0xFFF08A7E)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: Color(0xFFF08A7E)),
        ),
      ),
    );
  }
}

/// Mise en page commune des étapes : logo, progression, titre, contenu, bas de page.
class _StepScaffold extends StatelessWidget {
  const _StepScaffold({required this.title, required this.body, required this.child, required this.footer, this.step});

  final int? step;
  final String title;
  final String body;
  final Widget child;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      body: _HorizonBackdrop(
        height: 110,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (canPop)
                      Positioned(
                        left: 12,
                        child: IconButton.filledTonal(
                          tooltip: L10n.of(context).back,
                          style: IconButton.styleFrom(backgroundColor: JColors.surface, foregroundColor: JColors.text),
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                    if (step != null)
                      Semantics(
                        label: L10n.of(context).stepOf(step!, 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 1; i <= 2; i++) ...[
                              if (i > 1) const SizedBox(width: 8),
                              Container(
                                width: 34,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: i <= step! ? JColors.amber : JColors.border,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
                  children: [
                    const Center(child: JerichoMark(size: 84)),
                    Text(L10n.of(context).appName, textAlign: TextAlign.center, style: fraunces(30)),
                    const SizedBox(height: 18),
                    Text(title, textAlign: TextAlign.center, style: fraunces(30, height: 1.15)),
                    const SizedBox(height: 10),
                    Center(
                      child: Container(
                        width: 80,
                        height: 3,
                        decoration: BoxDecoration(color: JColors.amber, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: inter(15, height: 1.5, color: JColors.textMuted),
                    ),
                    const SizedBox(height: 22),
                    child,
                  ],
                ),
              ),
              Padding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 48), child: footer),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Déjà un compte ? Se connecter » : la question en gris, l'action en ambre.
class _SplitLink extends StatelessWidget {
  const _SplitLink(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final i = text.indexOf('?');
    final question = i < 0 ? '' : text.substring(0, i + 1);
    final action = i < 0 ? text : text.substring(i + 1).trim();
    return Text.rich(
      TextSpan(
        children: [
          if (question.isNotEmpty)
            TextSpan(
              text: '$question  ',
              style: inter(14, color: JColors.textMuted),
            ),
          TextSpan(
            text: action,
            style: inter(14, weight: FontWeight.w600, color: JColors.amber),
          ),
        ],
      ),
    );
  }
}

/// Une règle du mot de passe, cochée dès qu'elle est respectée.
class _PasswordRule extends StatelessWidget {
  const _PasswordRule({required this.label, required this.ok, this.optional = false});

  final String label;
  final bool ok;
  final bool optional;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6, bottom: 6),
    child: Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: ok
              ? Container(
                  key: const ValueKey(true),
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF3DAA5C)),
                  child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                )
              : Container(
                  key: const ValueKey(false),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: optional ? JColors.border : JColors.textMuted, width: 1.5),
                  ),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: inter(13.5, color: ok ? JColors.text : JColors.textMuted)),
        ),
      ],
    ),
  );
}

/// Les collines à l'aube, au pied des écrans d'accueil.
class _HorizonBackdrop extends StatelessWidget {
  const _HorizonBackdrop({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(left: 0, right: 0, bottom: 0, height: height, child: const DawnIllustration(DawnArt.horizon)),
      Positioned.fill(child: child),
    ],
  );
}
