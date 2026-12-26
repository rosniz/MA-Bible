import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/ambience.dart';
import '../../../core/audio/ambience_sheet.dart';
import '../../../core/language.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../bible/bible_providers.dart';
import '../kids_data.dart';
import 'kids_home_screen.dart';

/// Une histoire biblique : lue par la voix du téléphone, paragraphe par paragraphe,
/// avec la musique douce ; puis une question, une prière et le verset à retenir.
class KidsStoryScreen extends ConsumerStatefulWidget {
  const KidsStoryScreen({super.key, required this.storyId});

  final String storyId;

  @override
  ConsumerState<KidsStoryScreen> createState() => _KidsStoryScreenState();
}

class _KidsStoryScreenState extends ConsumerState<KidsStoryScreen> {
  final _tts = FlutterTts();
  late final Ambience _ambience = ref.read(ambienceProvider.notifier);

  /// Paragraphe lu (-1 : le titre, ou rien).
  int _reading = -1;
  bool _playing = false;
  int _run = 0;
  bool _ready = false;
  final _paragraphKeys = <GlobalKey>[];

  GlobalKey _keyFor(int i) {
    while (_paragraphKeys.length <= i) {
      _paragraphKeys.add(GlobalKey());
    }
    return _paragraphKeys[i];
  }

  /// Fait défiler jusqu'au paragraphe lu.
  void _follow(int i) {
    if (i < 0 || i >= _paragraphKeys.length) return;
    final ctx = _paragraphKeys[i].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.2, duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
    }
  }

  @override
  void initState() {
    super.initState();
    _ambience.hold();
  }

  @override
  void dispose() {
    _run++;
    _tts.stop();
    _ambience
      ..release()
      ..stop();
    super.dispose();
  }

  Future<bool> _prepare() async {
    if (_ready) return true;
    final code = ref.read(appLocaleProvider).languageCode == 'en' ? 'en-US' : 'fr-FR';
    await _tts.awaitSpeakCompletion(true);
    if (await _tts.isLanguageAvailable(code) != true) return false;
    await _tts.setLanguage(code);
    await _tts.setSpeechRate(0.43); // un peu plus lent, pour les enfants
    await _tts.setPitch(1.05);
    return _ready = true;
  }

  Future<void> _listen(KidsStory story) async {
    if (_playing) {
      _run++;
      await _tts.stop();
      _ambience.autoStop();
      setState(() {
        _playing = false;
        _reading = -1;
      });
      return;
    }
    if (!await _prepare()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L10n.of(context).noTtsVoice)));
      }
      return;
    }
    final run = ++_run;
    setState(() => _playing = true);
    _ambience.autoStart(); // la musique de fond démarre avec l'histoire
    final parts = [story.title, ...story.paragraphs];
    for (var i = 0; i < parts.length; i++) {
      if (run != _run || !mounted) return;
      setState(() => _reading = i - 1);
      _follow(i - 1);
      await _tts.speak(parts[i]);
    }
    if (run != _run || !mounted) return;
    _ambience.autoStop();
    setState(() {
      _playing = false;
      _reading = -1;
    });
    _reward(story);
  }

  void _reward(KidsStory story) {
    final stars = ref.read(kidsRewardsProvider.notifier).storyHeard(story.id);
    _celebrate(stars);
  }

  void _celebrate(int stars) {
    if (stars == 0 || !mounted) return;
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.star_rounded, color: JColors.amber),
              const SizedBox(width: 8),
              Expanded(child: Text(L10n.of(context).kidsStarsWon(stars))),
            ],
          ),
        ),
      );
  }

  void _openBible(KidsStory story) async {
    final repo = await ref.read(bibleRepositoryProvider.future);
    final r = repo.fromLsg(story.passage);
    ref.read(readerPositionProvider.notifier).open(r.bookId, r.chapter);
    if (mounted) context.go('/bible/read');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final storyAsync = ref.watch(kidsStoryProvider(widget.storyId));
    final music = ref.watch(ambienceProvider).playing;
    final heard = ref.watch(kidsRewardsProvider).stories.contains(widget.storyId);

    return Scaffold(
      body: storyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (story) {
          if (story == null) return Center(child: Text(l10n.errorGeneric));
          final memoryRef = ref.watch(kidsMemoryRefProvider(story.memory)).value ?? '';
          return Stack(
            children: [
              ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Bandeau aux couleurs de l'histoire.
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: story.colors,
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Stack(
                        children: [
                          Positioned(
                            right: -20,
                            bottom: -24,
                            child: Icon(story.iconData, size: 170, color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 4, 8, 26),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    IconButton(
                                      tooltip: l10n.back,
                                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                                      onPressed: () => context.pop(),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      tooltip: l10n.ambience,
                                      icon: Icon(
                                        music ? Icons.music_note_rounded : Icons.music_note_outlined,
                                        color: Colors.white,
                                      ),
                                      onPressed: () => showAmbienceSheet(context),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(story.iconData, color: Colors.white, size: 40),
                                      const SizedBox(height: 10),
                                      Text(story.title, style: fraunces(30, color: Colors.white, height: 1.15)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < story.paragraphs.length; i++)
                          AnimatedContainer(
                            key: _keyFor(i),
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _reading == i ? story.colors.last.withValues(alpha: 0.16) : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _reading == i ? story.colors.last.withValues(alpha: 0.6) : Colors.transparent,
                              ),
                            ),
                            child: Text(story.paragraphs[i], style: inter(18.5, height: 1.6)),
                          ),
                        const SizedBox(height: 8),
                        _InfoCard(
                          icon: Icons.lightbulb_rounded,
                          color: const Color(0xFF7FA8F5),
                          title: l10n.kidsThink,
                          body: story.question,
                        ),
                        const SizedBox(height: 12),
                        _InfoCard(
                          icon: Icons.front_hand_rounded,
                          color: const Color(0xFFE58FA8),
                          title: l10n.kidsLetsPray,
                          body: story.prayer,
                          action: FilledButton.icon(
                            onPressed: () => _celebrate(ref.read(kidsRewardsProvider.notifier).prayed()),
                            icon: const Icon(Icons.favorite_rounded),
                            label: Text(l10n.kidsIPrayed),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _InfoCard(
                          icon: Icons.extension_rounded,
                          color: JColors.amber,
                          title: l10n.kidsVerseToRemember,
                          body: '«\u00A0${story.memoryExcerpt}\u00A0»\n$memoryRef',
                          action: OutlinedButton.icon(
                            onPressed: () => context.push('/kids/verse/${story.id}'),
                            icon: const Icon(Icons.videogame_asset_rounded),
                            label: Text(l10n.kidsPlayWithVerse),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => _reward(story),
                          icon: Icon(heard ? Icons.check_circle_rounded : Icons.star_rounded),
                          label: Text(heard ? l10n.kidsStoryDone : l10n.kidsIReadIt),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _openBible(story),
                            icon: const Icon(Icons.menu_book_rounded),
                            label: Text(l10n.kidsReadInBible),
                          ),
                        ),
                      ],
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
              // Grand bouton « Écouter » toujours à portée de doigt, sur un fondu.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [JColors.background.withValues(alpha: 0), JColors.background, JColors.background],
                      stops: const [0, 0.45, 1],
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 28),
                      child: Center(
                        child: KidsGradientCard(
                          colors: story.colors,
                          radius: 40,
                          onTap: () => _listen(story),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _playing ? Icons.stop_rounded : Icons.headphones_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _playing ? l10n.kidsStop : l10n.kidsListenStory,
                                  style: inter(17, weight: FontWeight.w700, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.color, required this.title, required this.body, this.action});

  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: inter(15, weight: FontWeight.w700, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(body, style: inter(16, height: 1.5)),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}
