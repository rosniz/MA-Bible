import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/language.dart';
import '../../core/theme.dart';
import '../../core/widgets/dawn_scene.dart';
import '../bible/presentation/reader_appearance_sheet.dart';
import '../offline/offline_sync.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../bible/bible_providers.dart';
import '../combats/combat_providers.dart';
import '../combats/data/combat_models.dart';
import '../home_widget/home_widget_sync.dart';
import '../kids/kids_data.dart';
import '../kids/presentation/parent_lock.dart';
import '../onboarding/onboarding_screens.dart';
import '../onboarding/onboarding_state.dart';
import '../prayer/prayer_audio.dart';
import '../reminders/reminder_tile.dart';

const _appVersion = '1.0.0';
const _danger = Color(0xFFF08A7E);

class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final user = ref.watch(authControllerProvider);
    final profile = ref.watch(userProfileProvider);
    final favorites = ref.watch(favoritesProvider).length;
    final notes = ref.watch(notesProvider).length;
    final kids = ref.watch(kidsModeProvider);
    final combats = user == null ? const <Combat>[] : (ref.watch(combatsProvider).value ?? const <Combat>[]);

    final profileLabel = switch (profile) {
      UserProfile.child => l10n.profileChild,
      UserProfile.youth => l10n.profileYouth,
      UserProfile.adult => l10n.profileAdult,
      UserProfile.family => l10n.profileFamily,
      UserProfile.ministry => l10n.profileMinistry,
      null => '—',
    };

    final stats = user == null || kids
        ? [
            (Icons.star_outline_rounded, '$favorites', l10n.statFavorites),
            (Icons.sticky_note_2_outlined, '$notes', l10n.statNotes),
          ]
        : [
            (Icons.flag_outlined, '${combats.length}', l10n.statCombatsLed),
            (
              Icons.emoji_events_outlined,
              '${combats.where((c) => c.status == CombatStatus.victory).length}',
              l10n.statVictories,
            ),
            (
              Icons.local_fire_department_outlined,
              '${combats.fold<int>(0, (n, c) => n + c.daysCompleted)}',
              l10n.statPrayerDays,
            ),
          ];

    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              Bleed(
                by: 16,
                child: DawnHeader(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const JerichoLogo(size: 20),
                          const SizedBox(height: 18),
                          Text(l10n.meTitle, style: fraunces(28)),
                          const SizedBox(height: 4),
                          Text(l10n.meSubtitle, style: inter(14, color: JColors.textMuted)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: JColors.amber),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/illustrations/avatar_${(profile ?? UserProfile.adult).name}.webp',
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user == null || user.firstName.isEmpty ? l10n.withoutAccount : user.firstName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: fraunces(24),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.workspace_premium_outlined, color: JColors.amber, size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(profileLabel, style: inter(14, color: JColors.textMuted)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => context.push('/welcome/profile?edit=1'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            foregroundColor: JColors.text,
                            side: const BorderSide(color: JColors.amber),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 16, color: JColors.amber),
                          label: Text(l10n.editProfile, style: inter(13, weight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, (icon, value, label)) in stats.indexed) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          decoration: BoxDecoration(
                            color: JColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: JColors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(icon, color: JColors.amber, size: 26),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(value, style: inter(20, weight: FontWeight.w700)),
                                    Text(label, maxLines: 2, style: inter(11.5, color: JColors.textMuted, height: 1.2)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (user != null && !kids) ...[
                const SizedBox(height: 14),
                DawnCard(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  sceneWidth: 0.4,
                  onTap: () => context.go('/combats'),
                  child: Row(
                    children: [
                      const Icon(Icons.track_changes_rounded, color: JColors.amber, size: 36),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.spiritualJourney, style: fraunces(18)),
                            const SizedBox(height: 2),
                            Text(l10n.spiritualJourneyBody, style: inter(13, color: JColors.textMuted)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: JColors.text),
                    ],
                  ),
                ),
              ] else if (user == null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: JColors.amberSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: JColors.amberBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.notSignedIn, style: inter(14.5, height: 1.5)),
                      const SizedBox(height: 14),
                      FilledButton(onPressed: () => context.push('/welcome/account'), child: Text(l10n.createAccount)),
                      TextButton(
                        onPressed: () => context.push('/welcome/account?mode=login'),
                        child: Text(
                          l10n.login,
                          style: inter(15, weight: FontWeight.w600, color: JColors.amber),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Text(l10n.settingsTitle, style: fraunces(22)),
              const SizedBox(height: 10),
              if (user != null)
                _SettingTile(
                  icon: Icons.person_outline_rounded,
                  title: l10n.myAccount,
                  subtitle: user.email,
                  onTap: () async {
                    if (await askParentPin(context, ref) && context.mounted) _accountSheet(context, ref, user);
                  },
                ),
              _SettingCard(
                child: ReminderTile(
                  contentPadding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                  leading: const _IconTile(Icons.notifications_none_rounded),
                  titleStyle: fraunces(16.5),
                ),
              ),
              _SettingTile(
                icon: Icons.text_fields_rounded,
                title: l10n.readerAppearance,
                subtitle: l10n.readerAppearanceBody,
                onTap: () => showReaderAppearanceSheet(context),
              ),
              const _VoiceTile(),
              if (user != null) const _OfflineTile(),
              const _LanguageTile(),
              _SettingTile(
                icon: Icons.wallpaper_rounded,
                title: l10n.wallpaperTitle,
                subtitle: l10n.wallpaperBody,
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  if (!await openWallpaperPicker()) {
                    messenger.showSnackBar(SnackBar(content: Text(l10n.wallpaperUnavailable)));
                  }
                },
              ),
              _SettingTile(
                icon: Icons.bookmark_border_rounded,
                title: l10n.myVerses,
                subtitle: '${l10n.favoritesCount(favorites)} · ${l10n.notesCount(notes)}',
                onTap: () => context.push('/my-verses'),
              ),
              const _KidsModeTile(),
              if (!kids)
                _SettingTile(
                  icon: Icons.volunteer_activism_outlined,
                  title: l10n.supportTitle,
                  subtitle: l10n.supportTileBody,
                  onTap: () => context.push('/support'),
                ),
              _SettingTile(
                icon: Icons.info_outline_rounded,
                title: l10n.aboutJericho,
                subtitle: l10n.aboutBody(_appVersion),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: l10n.appName,
                  applicationVersion: _appVersion,
                  applicationIcon: const JerichoMark(size: 48),
                  applicationLegalese: l10n.aboutLegalese,
                ),
              ),
            ],
          ),
          // Une bande sombre sous la barre d'état pour que le texte n'y passe pas.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: MediaQuery.paddingOf(context).top,
            child: const ColoredBox(color: JColors.background),
          ),
        ],
      ),
    );
  }

  Future<void> _accountSheet(BuildContext context, WidgetRef ref, AuthUser user) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    return _showAccountSheet(context, ref, user);
  }

  Future<void> _showAccountSheet(BuildContext context, WidgetRef ref, AuthUser user) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final l10n = L10n.of(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.myAccount, style: fraunces(22)),
              const SizedBox(height: 14),
              if (user.firstName.isNotEmpty) Text(user.firstName, style: inter(16, weight: FontWeight.w600)),
              Text(user.email, style: inter(14, color: JColors.textMuted)),
              const SizedBox(height: 16),
              for (final (icon, label, dialog) in [
                (Icons.badge_outlined, l10n.changeFirstName, _FirstNameDialog(initial: user.firstName) as Widget),
                (
                  Icons.lock_reset_rounded,
                  user.hasPassword ? l10n.changePassword : l10n.choosePassword,
                  const _PasswordDialog(),
                ),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _IconTile(icon),
                  title: Text(label, style: inter(15.5, weight: FontWeight.w500)),
                  trailing: const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final messenger = ScaffoldMessenger.of(context);
                    final done = await showDialog<String>(context: context, builder: (_) => dialog);
                    if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
                  },
                ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  ref.read(authControllerProvider.notifier).logout();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: JColors.text,
                  side: const BorderSide(color: JColors.border),
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: Text(l10n.logout),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final messenger = ScaffoldMessenger.of(context);
                  final deleted = await showDialog<bool>(
                    context: context,
                    builder: (_) => const _DeleteAccountDialog(),
                  );
                  if (deleted == true) messenger.showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
                },
                style: TextButton.styleFrom(foregroundColor: _danger, minimumSize: const Size.fromHeight(44)),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.deleteAccount),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Fenêtre commune : un formulaire, une action, et l'erreur du serveur s'il y en a une.
abstract class _ActionDialogState<T extends ConsumerStatefulWidget> extends ConsumerState<T> {
  bool busy = false;
  String? error;

  /// Lance l'action ; ferme la fenêtre avec [done] si elle réussit.
  Future<void> run(Future<void> Function() action, String done) async {
    final l10n = L10n.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
      if (mounted) Navigator.pop(context, done);
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = e.isNetwork ? l10n.networkError : (e.message ?? l10n.errorGeneric);
        });
      }
    }
  }

  Widget dialog({required String title, required List<Widget> fields, required VoidCallback? onSave}) {
    final l10n = L10n.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(title, style: fraunces(22)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...fields,
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error!, style: inter(13.5, color: _danger, height: 1.4)),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: busy ? null : () => Navigator.pop(context), child: Text(l10n.cancel)),
        TextButton(
          onPressed: busy ? null : onSave,
          child: busy
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.save),
        ),
      ],
    );
  }
}

class _FirstNameDialog extends ConsumerStatefulWidget {
  const _FirstNameDialog({required this.initial});

  final String initial;

  @override
  ConsumerState<_FirstNameDialog> createState() => _FirstNameDialogState();
}

class _FirstNameDialogState extends _ActionDialogState<_FirstNameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final name = _name.text.trim();
    return dialog(
      title: l10n.changeFirstName,
      fields: [
        TextField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.givenName],
          decoration: InputDecoration(labelText: l10n.firstName),
          onChanged: (_) => setState(() {}),
        ),
      ],
      onSave: name.isEmpty || name == widget.initial
          ? null
          : () => run(() => ref.read(authControllerProvider.notifier).updateFirstName(name), l10n.firstNameSaved),
    );
  }
}

class _PasswordDialog extends ConsumerStatefulWidget {
  const _PasswordDialog();

  @override
  ConsumerState<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends _ActionDialogState<_PasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final next = _next.text;
    // Compte créé avec Google : il choisit un premier mot de passe, sans ancien à donner.
    final hasPassword = ref.watch(authControllerProvider)?.hasPassword ?? true;
    final valid = (!hasPassword || _current.text.isNotEmpty) && next.length >= 8 && !RegExp(r'^\d+$').hasMatch(next);
    return dialog(
      title: hasPassword ? l10n.changePassword : l10n.choosePassword,
      fields: [
        if (hasPassword) ...[
          TextField(
            controller: _current,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(labelText: l10n.currentPassword),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: _next,
          obscureText: _obscure,
          autofillHints: const [AutofillHints.newPassword],
          decoration: InputDecoration(
            labelText: l10n.newPassword,
            helperText: '${l10n.pwRuleLength} · ${l10n.pwRuleNotNumeric}',
            helperMaxLines: 2,
            suffixIcon: IconButton(
              tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ],
      onSave: valid
          ? () => run(
              () => ref.read(authControllerProvider.notifier).changePassword(current: _current.text, next: next),
              l10n.passwordChanged,
            )
          : null,
    );
  }
}

/// Confirme la suppression du compte avec le mot de passe.
class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l10n = L10n.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).deleteAccount(_password.text);
      if (mounted) Navigator.pop(context, true);
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.isNetwork ? l10n.networkError : (e.message ?? l10n.errorGeneric);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final hasPassword = ref.watch(authControllerProvider)?.hasPassword ?? true;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.deleteAccountTitle, style: fraunces(22)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasPassword ? l10n.deleteAccountBody : l10n.deleteAccountBodyGoogle,
            style: inter(14, color: JColors.textMuted, height: 1.45),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: hasPassword,
            keyboardType: hasPassword ? null : TextInputType.emailAddress,
            autofillHints: hasPassword ? const [AutofillHints.password] : null,
            decoration: InputDecoration(
              labelText: hasPassword ? l10n.password : l10n.confirmWithEmail,
              errorText: _error,
              errorMaxLines: 3,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: Text(l10n.cancel)),
        TextButton(
          onPressed: _busy || _password.text.isEmpty ? null : _delete,
          style: TextButton.styleFrom(foregroundColor: _danger),
          child: _busy
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.deleteForever),
        ),
      ],
    );
  }
}

/// Une carte de réglage : icône dorée, titre, détail et chevron.
class _SettingCard extends StatelessWidget {
  const _SettingCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: JColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: JColors.border),
      ),
      child: child,
    ),
  );
}

class _IconTile extends StatelessWidget {
  const _IconTile(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(color: JColors.amberSurface, borderRadius: BorderRadius.circular(12)),
    child: Icon(icon, color: JColors.amber, size: 22),
  );
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.icon, required this.title, required this.subtitle, this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _SettingCard(
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      leading: _IconTile(icon),
      title: Text(title, style: fraunces(16.5)),
      subtitle: Text(subtitle, style: inter(13, color: JColors.textMuted)),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
      onTap: onTap,
    ),
  );
}

/// Hors ligne : quand télécharger la prière du jour, et place occupée.
/// Mode enfant : l'activer (avec un code parent) ou le quitter (code demandé).
class _KidsModeTile extends ConsumerWidget {
  const _KidsModeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final on = ref.watch(kidsModeProvider);
    return _SettingTile(
      icon: on ? Icons.lock_open_rounded : Icons.child_care_rounded,
      title: on ? l10n.kidsModeLeave : l10n.kidsModeTitle,
      subtitle: on ? l10n.kidsModeLeaveBody : l10n.kidsModeBody,
      onTap: () async {
        if (on) {
          if (await askParentPin(context, ref)) {
            ref.read(kidsModeProvider.notifier).disable();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.kidsModeOff)));
            }
          }
        } else if (await enableKidsMode(context, ref) && context.mounted) {
          context.go('/today');
        }
      },
    );
  }
}

class _OfflineTile extends ConsumerWidget {
  const _OfflineTile();

  static String _size(int bytes) {
    final mb = bytes / (1024 * 1024);
    return mb < 0.1 ? '0 Mo' : '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} Mo';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final mode = ref.watch(offlineDownloadProvider);
    final bytes = ref.watch(offlineStorageProvider).value ?? 0;
    String label(OfflineDownload m) => switch (m) {
      OfflineDownload.wifi => l10n.offlineWifi,
      OfflineDownload.always => l10n.offlineAlways,
      OfflineDownload.never => l10n.offlineNever,
    };

    void open() => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final current = ref.watch(offlineDownloadProvider);
          final used = ref.watch(offlineStorageProvider).value ?? 0;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.offlineTitle, style: fraunces(22)),
                  const SizedBox(height: 6),
                  Text(l10n.offlineHint, style: inter(13.5, color: JColors.textMuted, height: 1.4)),
                  const SizedBox(height: 12),
                  Text(l10n.offlineDownloadTitle, style: inter(14, weight: FontWeight.w600)),
                  for (final m in OfflineDownload.values)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(label(m), style: inter(15.5, weight: FontWeight.w500)),
                      trailing: m == current ? const Icon(Icons.check_rounded, color: JColors.amber) : null,
                      onTap: () => ref.read(offlineDownloadProvider.notifier).set(m),
                    ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(l10n.offlineStorage(_size(used)), style: inter(14, color: JColors.textMuted)),
                      ),
                      TextButton(
                        onPressed: used == 0
                            ? null
                            : () async {
                                await ref.read(offlineSyncProvider.notifier).freeSpace();
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(l10n.offlineCleared)));
                                }
                              },
                        child: Text(l10n.offlineClear),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    return _SettingTile(
      icon: Icons.download_for_offline_outlined,
      title: l10n.offlineTitle,
      subtitle: '${label(mode)} · ${_size(bytes)}',
      onTap: open,
    );
  }
}

/// Voix de la prière lue (« Prier les yeux fermés »).
class _VoiceTile extends ConsumerWidget {
  const _VoiceTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final voice = ref.watch(prayerVoiceProvider);
    String label(PrayerVoice v) => v == PrayerVoice.female ? l10n.voiceFemale : l10n.voiceMale;

    Future<void> pick() async {
      final picked = await showModalBottomSheet<PrayerVoice>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(l10n.prayerVoice, style: fraunces(22)),
              ),
              for (final v in PrayerVoice.values)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  title: Text(label(v), style: inter(16, weight: FontWeight.w500)),
                  trailing: v == voice ? const Icon(Icons.check_rounded, color: JColors.amber) : null,
                  onTap: () => Navigator.pop(ctx, v),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
      if (picked != null) ref.read(prayerVoiceProvider.notifier).set(picked);
    }

    return _SettingTile(
      icon: Icons.record_voice_over_outlined,
      title: l10n.prayerVoice,
      subtitle: label(voice),
      onTap: pick,
    );
  }
}

/// Langue de l'app, et donc de la Bible (Segond en français, World English Bible en anglais).
class _LanguageTile extends ConsumerWidget {
  const _LanguageTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final choice = ref.watch(appLanguageProvider);
    String label(AppLanguage l) => switch (l) {
      AppLanguage.system => l10n.languageSystem,
      AppLanguage.fr => 'Français',
      AppLanguage.en => 'English',
    };
    final bible = ref.watch(appLocaleProvider).languageCode == 'en' ? 'World English Bible' : 'Louis Segond 1910';

    Future<void> pick() async {
      final picked = await showModalBottomSheet<AppLanguage>(
        context: context,
        backgroundColor: JColors.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                  child: Text(l10n.languageTitle, style: fraunces(22)),
                ),
                for (final l in AppLanguage.values)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    title: Text(label(l), style: inter(16, weight: FontWeight.w500)),
                    subtitle: l == AppLanguage.system
                        ? null
                        : Text(
                            l == AppLanguage.fr ? 'Bible : Louis Segond 1910' : 'Bible: World English Bible',
                            style: inter(13, color: JColors.textMuted),
                          ),
                    trailing: l == choice ? const Icon(Icons.check_rounded, color: JColors.amber) : null,
                    onTap: () => Navigator.pop(ctx, l),
                  ),
              ],
            ),
          ),
        ),
      );
      if (picked != null) ref.read(appLanguageProvider.notifier).set(picked);
    }

    return _SettingTile(
      icon: Icons.translate_rounded,
      title: l10n.languageTitle,
      subtitle: '${label(choice)} · $bible',
      onTap: pick,
    );
  }
}
