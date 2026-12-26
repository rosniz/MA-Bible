import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../core/widgets/speak_button.dart';
import '../../onboarding/onboarding_screens.dart';
import '../../../l10n/app_localizations.dart';
import '../../bible/bible_providers.dart';
import '../../combats/combat_providers.dart';
import '../../combats/data/combat_models.dart';
import '../../onboarding/onboarding_state.dart';
import '../data/meditation.dart';
import '../meditate_providers.dart';
import 'mic_button.dart';

/// Conversation avec le guide. Sans [sessionId], la méditation est créée au
/// premier message, à partir de [start] (passage, combat ou libre).
class MeditationChatScreen extends ConsumerStatefulWidget {
  const MeditationChatScreen({super.key, this.sessionId, this.start = const MeditationStart()});

  final int? sessionId;
  final MeditationStart start;

  @override
  ConsumerState<MeditationChatScreen> createState() => _MeditationChatScreenState();
}

class _MeditationChatScreenState extends ConsumerState<MeditationChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  int? _id;
  String _title = '';
  CombatVerse? _passage;
  final _messages = <MeditationMessage>[];
  String? _pending; // message envoyé, en attente de la réponse
  String? _error;
  bool _loading = false;

  // Sans compte : conversation gardée ici seulement, quelques messages gratuits par jour.
  late final bool _guest = ref.read(meditationRepositoryProvider) == null;
  int? _remaining;
  bool _limitReached = false;

  MeditationRepository get _repo => ref.read(meditationRepositoryProvider)!;

  @override
  void initState() {
    super.initState();
    _id = widget.sessionId;
    if (_id != null) _load();
    _input.addListener(() => setState(() {}));
    // Sujet choisi depuis l'onglet Méditer : la conversation démarre seule.
    if (_id == null && widget.start.topic != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _send(L10n.of(context).meditateTopicPrompt(widget.start.topic!));
      });
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final s = await _repo.get(_id!);
      setState(() {
        _title = s.summary.title;
        _passage = s.summary.passage;
        _messages
          ..clear()
          ..addAll(s.messages);
        _loading = false;
      });
      _toBottom();
    } catch (e) {
      setState(() {
        _loading = false;
        _error = _message(e);
      });
    }
  }

  String _message(Object e) {
    final l10n = L10n.of(context);
    return isNetworkError(e) ? l10n.networkError : (apiErrorMessage(e) ?? l10n.errorGeneric);
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  });

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _pending != null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _pending = text;
      _error = null;
      _input.clear();
    });
    _toBottom();
    try {
      if (_guest) {
        final r = await ref
            .read(guestMeditationProvider)
            .send(
              widget.start,
              text,
              _messages,
              profile: (ref.read(userProfileProvider) ?? UserProfile.adult).name,
              language: Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'fr',
            );
        _messages.addAll([MeditationMessage(fromGuide: false, text: text), r.reply]);
        if (_title.isEmpty) _title = r.title;
        _passage ??= r.passage;
        _remaining = r.remaining;
        if (mounted) setState(() => _pending = null);
        _toBottom();
        return;
      }
      if (_id == null) {
        final s = await _repo.start(
          widget.start,
          text,
          profile: (ref.read(userProfileProvider) ?? UserProfile.adult).name,
          language: Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'fr',
        );
        _id = s.summary.id;
        _title = s.summary.title;
        _passage = s.summary.passage;
        _messages
          ..clear()
          ..addAll(s.messages);
      } else {
        _messages.addAll(await _repo.send(_id!, text));
      }
      ref.invalidate(meditationsProvider);
      if (mounted) setState(() => _pending = null);
    } on GuestLimitReached {
      if (!mounted) return;
      setState(() {
        _limitReached = true;
        _remaining = 0;
        _pending = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _message(e);
        _pending = null;
        _input.text = text; // rien n'est perdu : on peut renvoyer
      });
    }
    _toBottom();
  }

  Future<void> _delete() async {
    final l10n = L10n.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.deleteMeditationConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok != true || _id == null) return;
    try {
      await _repo.delete(_id!);
      ref.invalidate(meditationsProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_message(e))));
    }
  }

  List<String> _starters(L10n l10n) {
    if (widget.start.hasPassage) return [l10n.starterVerse1, l10n.starterVerse2, l10n.starterVerse3];
    if (widget.start.combatId != null) return [l10n.starterCombat1, l10n.starterCombat2, l10n.starterCombat3];
    return [l10n.starterFree1, l10n.starterFree2, l10n.starterFree3];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final suggestions = _pending != null
        ? const <String>[]
        : (_messages.isEmpty
              ? _starters(l10n)
              : (_messages.last.fromGuide ? _messages.last.suggestions : const <String>[]));

    return SpeakScope(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _title.isEmpty ? l10n.newMeditation : _title,
            overflow: TextOverflow.ellipsis,
            style: inter(16, weight: FontWeight.w600),
          ),
          actions: [
            if (_id != null)
              PopupMenuButton<String>(
                onSelected: (_) => _delete(),
                itemBuilder: (_) => [PopupMenuItem(value: 'delete', child: Text(l10n.deleteMeditation))],
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      children: [
                        _ContextCard(start: widget.start, passage: _passage),
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 16),
                          child: Text(l10n.aiDisclaimer, style: inter(12, color: JColors.textMuted)),
                        ),
                        if (_guest && !_limitReached)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              children: [
                                const Icon(Icons.person_outline_rounded, size: 16, color: JColors.amber),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _remaining == null ? l10n.guestBannerStart : l10n.guestBanner(_remaining!),
                                    style: inter(12, color: JColors.amber),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (_messages.isEmpty && _pending == null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(l10n.meditateHeroTitle, style: fraunces(24, height: 1.25)),
                          ),
                        for (final m in _messages) m.fromGuide ? _GuideMessage(message: m) : _UserMessage(text: m.text),
                        if (_pending != null) ...[_UserMessage(text: _pending!), const _Thinking()],
                        if (_limitReached) const _GuestLimitCard(),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline_rounded, size: 18, color: Theme.of(context).colorScheme.error),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(_error!, style: inter(14, color: Theme.of(context).colorScheme.error)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
            if (suggestions.isNotEmpty && !_limitReached)
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: suggestions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ActionChip(
                    label: Text(suggestions[i], style: inter(13)),
                    onPressed: () => _send(suggestions[i]),
                  ),
                ),
              ),
            if (!_limitReached) _InputBar(controller: _input, busy: _pending != null, onSend: _send),
          ],
        ),
      ),
    );
  }
}

/// Rappel de ce qui est médité : le passage (texte local) ou le combat.
class _ContextCard extends ConsumerWidget {
  const _ContextCard({required this.start, required this.passage});

  final MeditationStart start;
  final CombatVerse? passage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context);
    final repo = ref.watch(bibleRepositoryProvider).value;

    String? text, reference;
    if (passage != null) {
      text = passage!.text;
      reference = '${repo?.book(passage!.bookId).name(locale) ?? ''} ${passage!.chapter}:${passage!.span}';
    } else if (start.hasPassage) {
      final verses =
          ref.watch(chapterVersesProvider((bookId: start.bookId!, chapter: start.chapter!))).value ?? const [];
      final end = start.verseEnd ?? start.verseStart!;
      final picked = verses.where((v) => v.number >= start.verseStart! && v.number <= end).toList();
      text = picked.map((v) => v.text).join(' ');
      final span = end == start.verseStart ? '${start.verseStart}' : '${start.verseStart}-$end';
      reference = '${repo?.book(start.bookId!).name(locale) ?? ''} ${start.chapter}:$span';
    }

    Combat? combat;
    if (start.combatId != null) combat = ref.watch(combatProvider(start.combatId!));

    if (text == null && combat == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: JColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JColors.border),
      ),
      child: text != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('« $text »', style: fraunces(18, weight: FontWeight.w500, height: 1.5)),
                const SizedBox(height: 10),
                Text(reference ?? '', style: inter(13, color: JColors.textMuted)),
              ],
            )
          : Row(
              children: [
                Icon(combat!.category.icon, color: JColors.amber, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(combat.title, style: fraunces(18, height: 1.3))),
              ],
            ),
    );
  }
}

class _GuideMessage extends ConsumerWidget {
  const _GuideMessage({required this.message});

  final MeditationMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context);
    final repo = ref.watch(bibleRepositoryProvider).value;
    final l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, right: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: JColors.surfaceHigh, shape: BoxShape.circle),
            child: const JerichoMark(size: 26),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: BoxDecoration(
                color: JColors.surface,
                border: Border.all(color: JColors.border),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(message.text, style: inter(15, height: 1.55)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: SpeakButton(
                        id: 'guide:${identityHashCode(message)}',
                        text: [message.text, for (final v in message.verses) v.text].join('\n'),
                      ),
                    ),
                  ),
                  for (final v in message.verses)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: DawnCard(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                        onTap: () {
                          ref.read(readerPositionProvider.notifier).open(v.bookId, v.chapter);
                          context.go('/bible/read');
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.menu_book_outlined, size: 16, color: JColors.amber),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.keyVerse.toUpperCase(),
                                  style: inter(11, weight: FontWeight.w700, letterSpacing: 1.4, color: JColors.amber),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('« ${v.text} »', style: fraunces(17, weight: FontWeight.w600, height: 1.35)),
                            const SizedBox(height: 8),
                            Text(
                              '${repo?.book(v.bookId).name(locale) ?? ''} ${v.chapter}:${v.span}',
                              style: inter(13, color: JColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserMessage extends StatelessWidget {
  const _UserMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: JColors.amberSurface,
        border: Border.all(color: JColors.amberBorder),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(4),
        ),
      ),
      child: Text(text, style: inter(15, height: 1.45)),
    ),
  );
}

class _Thinking extends StatelessWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        const SizedBox(width: 12),
        Text(L10n.of(context).guideThinking, style: inter(14, color: JColors.textMuted)),
      ],
    ),
  );
}

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.busy, required this.onSend});

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final canSend = !busy && controller.text.trim().isNotEmpty;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            MicButton(controller: controller),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                maxLength: 2000,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.messageHint,
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: JColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: JColors.border),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: l10n.send,
              onPressed: canSend ? onSend : null,
              icon: const Icon(Icons.arrow_upward_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fin des messages gratuits : créer un compte pour continuer.
class _GuestLimitCard extends StatelessWidget {
  const _GuestLimitCard();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: JColors.amberSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JColors.amberBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.auto_awesome_rounded, color: JColors.amber),
          const SizedBox(height: 10),
          Text(l10n.guestLimitTitle, style: fraunces(20, height: 1.3)),
          const SizedBox(height: 8),
          Text(l10n.guestLimitBody, style: inter(14, color: JColors.textMuted, height: 1.5)),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => context.push('/welcome/account'), child: Text(l10n.createAccount)),
          TextButton(onPressed: () => context.push('/welcome/account?mode=login'), child: Text(l10n.login)),
        ],
      ),
    );
  }
}
