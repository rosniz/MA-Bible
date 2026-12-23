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
        child: Text(widget.editMode ? l10n.save : l10n.continueLabel),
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
              child: Image.asset(avatar, width: 60, height: 60, fit: BoxFit.cover, excludeFromSemantics: true),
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
                : Text(_login ? l10n.login : l10n.createAccount),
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
            child: Text(
              _login ? l10n.noAccountYet : l10n.alreadyAccount,
              style: inter(14, weight: FontWeight.w500, color: JColors.amber),
            ),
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
              if (!_login) ...[
                _Field(
                  controller: _firstName,
                  label: l10n.firstName,
                  autofill: const [AutofillHints.givenName],
                  capitalization: TextCapitalization.words,
                  validator: (v) => (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
                ),
                const SizedBox(height: 12),
              ],
              _Field(
                controller: _email,
                label: l10n.email,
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
                obscure: _obscure,
                helper: _login ? null : l10n.passwordHelp,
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
                  return !_login && s.length < 8 ? l10n.passwordTooShort : null;
                },
              ),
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

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.validator,
    this.keyboard,
    this.autofill,
    this.capitalization = TextCapitalization.none,
    this.obscure = false,
    this.helper,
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
  final String? helper;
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
      style: inter(16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: inter(15, color: JColors.textMuted),
        helperText: helper,
        helperStyle: inter(12, color: JColors.textMuted),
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
    final l10n = L10n.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const JerichoLogo(size: 18),
        actions: [
          if (step != null)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                child: Text(l10n.stepOf(step!, 2), style: inter(13, color: JColors.textMuted)),
              ),
            ),
        ],
      ),
      body: _HorizonBackdrop(
        height: 110,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              if (step != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      for (var i = 1; i <= 2; i++) ...[
                        if (i > 1) const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: i <= step! ? JColors.amber : JColors.border,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                  children: [
                    Text(title, style: fraunces(32, height: 1.15)),
                    const SizedBox(height: 10),
                    Text(body, style: inter(15, height: 1.5, color: JColors.textMuted)),
                    const SizedBox(height: 24),
                    child,
                  ],
                ),
              ),
              Padding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 64), child: footer),
            ],
          ),
        ),
      ),
    );
  }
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
