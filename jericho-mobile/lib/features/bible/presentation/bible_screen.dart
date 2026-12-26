import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/ambience.dart';
import '../../../core/audio/ambience_sheet.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../meditate/data/meditation.dart';
import '../../onboarding/onboarding_screens.dart';
import '../../share/share_card.dart';
import '../bible_providers.dart';
import '../data/bible_models.dart';
import '../read_aloud.dart';
import '../reader_appearance.dart';
import 'reader_appearance_sheet.dart';
import 'book_picker_sheet.dart';
import 'note_sheet.dart';

class BibleScreen extends ConsumerStatefulWidget {
  const BibleScreen({super.key});

  @override
  ConsumerState<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends ConsumerState<BibleScreen> {
  final _selection = <VerseRef>{};
  final _scroll = ScrollController();
  final _verseKeys = <int, GlobalKey>{};

  /// Un chapitre est marqué lu quand on arrive à sa fin après y être resté un moment
  /// (feuilleter ne compte pas).
  static const _minReading = Duration(seconds: 12);
  DateTime _openedAt = DateTime.now();
  Timer? _readCheck;

  @override
  void initState() {
    super.initState();
    _watchReading();
  }

  void _watchReading() {
    _openedAt = DateTime.now();
    _readCheck?.cancel();
    _readCheck = Timer.periodic(const Duration(seconds: 3), (t) {
      if (!mounted || !_scroll.hasClients) return;
      final pos = _scroll.position;
      final atEnd = pos.pixels >= pos.maxScrollExtent - 80;
      if (atEnd && DateTime.now().difference(_openedAt) >= _minReading) {
        t.cancel();
        ref.read(readChaptersProvider.notifier).set(ref.read(readerPositionProvider), true);
      }
    });
  }

  void _goTo(void Function() move) {
    move();
    setState(_selection.clear);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _readCheck?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// Lit le chapitre à voix haute, depuis le premier verset sélectionné s'il y en a.
  Future<void> _readAloud() async {
    final from = _selection.isEmpty ? 1 : _selection.map((r) => r.verse).reduce((a, b) => a < b ? a : b);
    setState(_selection.clear);
    final result = await ref.read(readAloudProvider.notifier).start(fromVerse: from);
    if (result == ReadAloudStart.noVoice && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L10n.of(context).noTtsVoice)));
    }
  }

  /// Garde le verset lu à l'écran, au premier quart de la page.
  void _follow(int verse) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final ctx = _verseKeys[verse]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.25,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
        return;
      }
      // Verset pas encore construit (page défilée ailleurs) : on s'en approche, puis on ajuste.
      final count = ref.read(chapterVersesProvider(ref.read(readerPositionProvider))).value?.length ?? 0;
      if (count == 0) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent * (verse - 1) / count);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _verseKeys[verse]?.currentContext;
        if (ctx != null && mounted) Scrollable.ensureVisible(ctx, alignment: 0.25);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final repoAsync = ref.watch(bibleRepositoryProvider);
    final reading = ref.watch(readAloudProvider);
    ref.listen(readerPositionProvider, (prev, next) {
      // La lecture à voix haute tourne la page toute seule.
      if (prev == next) return;
      _watchReading();
      setState(_selection.clear);
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
    ref.listen(readAloudProvider, (prev, next) {
      if (next != null && next.verse != prev?.verse) _follow(next.verse);
    });

    // Thème de lecture (nuit, sépia, jour) : il ne couvre que cette page.
    final palette = ReaderPalette.forTheme(ref.watch(readerAppearanceProvider).theme);
    final theme = Theme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: palette.isLight ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Theme(
        data: theme.copyWith(extensions: [palette], scaffoldBackgroundColor: palette.background),
        child: Scaffold(
          body: IconTheme.merge(
            data: IconThemeData(color: palette.text),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: palette.text),
              child: SafeArea(
                bottom: false,
                child: repoAsync.when(
                  loading: () => _Centered(text: l10n.loadingBible),
                  error: (e, _) => _Centered(text: '${l10n.errorGeneric}\n$e'),
                  data: (repo) {
                    final pos = ref.watch(readerPositionProvider);
                    final book = repo.book(pos.bookId);
                    final position = ref.read(readerPositionProvider.notifier);
                    return Column(
                      children: [
                        _ReaderHeader(
                          title: '${book.name(Localizations.localeOf(context))} ${pos.chapter}',
                          translation: repo.translation == 'LSG1910' ? 'LSG' : repo.translation,
                          onPickBook: () => showBookPicker(
                            context,
                            repo.books,
                            (b, c) => _goTo(() => position.open(b, c)),
                            current: pos,
                          ),
                          onSearch: () => context.push('/bible/search'),
                          reading: reading != null,
                          onReadAloud: reading == null ? _readAloud : ref.read(readAloudProvider.notifier).stop,
                        ),
                        Expanded(
                          child: GestureDetector(
                            onHorizontalDragEnd: (d) {
                              final v = d.primaryVelocity ?? 0;
                              if (v < -400) _goTo(() => position.next(repo.books));
                              if (v > 400) _goTo(() => position.previous(repo.books));
                            },
                            child: _ChapterView(
                              chapterRef: pos,
                              title: '${book.name(Localizations.localeOf(context))} ${pos.chapter}',
                              chapterCount: book.chapterCount,
                              controller: _scroll,
                              verseKeys: _verseKeys,
                              readingVerse: reading?.verse,
                              selection: _selection,
                              onToggle: (r) =>
                                  setState(() => _selection.contains(r) ? _selection.remove(r) : _selection.add(r)),
                              onPrevious: pos.bookId == 1 && pos.chapter == 1
                                  ? null
                                  : () => _goTo(() => position.previous(repo.books)),
                              onNext: pos.bookId == repo.books.length && pos.chapter == book.chapterCount
                                  ? null
                                  : () => _goTo(() => position.next(repo.books)),
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: reading == null || _selection.isNotEmpty
                              ? const SizedBox(width: double.infinity)
                              : _ReadAloudBar(
                                  label: '${book.name(Localizations.localeOf(context))} ${pos.chapter}',
                                  state: reading,
                                ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: _selection.isEmpty
                              ? const SizedBox(width: double.infinity)
                              : _SelectionPanel(
                                  label: _selectionLabel(book.name(Localizations.localeOf(context)), pos.chapter),
                                  current: _currentHighlight(),
                                  selection: _selection.toList(),
                                  onDone: () => setState(_selection.clear),
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Couleur commune à toute la sélection, pour la cocher dans le panneau.
  HighlightColor? _currentHighlight() {
    final highlights = ref.read(highlightsProvider);
    final colors = _selection.map((r) => highlights[r]).toSet();
    return colors.length == 1 ? colors.first : null;
  }

  String _selectionLabel(String bookName, int chapter) {
    final nums = _selection.map((r) => r.verse).toList()..sort();
    final contiguous = nums.last - nums.first == nums.length - 1;
    final verses = nums.length == 1
        ? '${nums.first}'
        : contiguous
        ? '${nums.first}-${nums.last}'
        : nums.join(', ');
    return '$bookName $chapter:$verses';
  }
}

class _ReaderHeader extends StatelessWidget {
  const _ReaderHeader({
    required this.title,
    required this.translation,
    required this.onPickBook,
    required this.onSearch,
    required this.reading,
    required this.onReadAloud,
  });

  final String title;
  final String translation;
  final VoidCallback onPickBook;
  final VoidCallback onSearch;
  final bool reading;
  final VoidCallback onReadAloud;

  @override
  Widget build(BuildContext context) {
    final p = ReaderPalette.of(context);
    final l10n = L10n.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 10, 12, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.border.withValues(alpha: 0.6))),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: l10n.bibleBooks,
                icon: Icon(Icons.arrow_back_rounded, color: p.text),
                onPressed: () => context.go('/bible'),
              ),
              const SizedBox(width: 2),
              const JerichoMark(size: 34),
              const Spacer(),
              _RoundButton(tooltip: l10n.search, onTap: onSearch, child: const Icon(Icons.search_rounded, size: 22)),
              const SizedBox(width: 6),
              _RoundButton(
                tooltip: l10n.plansTitle,
                onTap: () => context.push('/plans'),
                child: const Icon(Icons.event_note_outlined, size: 21),
              ),
              const SizedBox(width: 6),
              _RoundButton(
                tooltip: reading ? l10n.stopReading : l10n.readAloud,
                onTap: onReadAloud,
                active: reading,
                child: Icon(reading ? Icons.stop_rounded : Icons.record_voice_over_outlined, size: 21),
              ),
              const SizedBox(width: 6),
              Consumer(
                builder: (context, ref, _) => _RoundButton(
                  tooltip: l10n.ambience,
                  onTap: () => showAmbienceSheet(context),
                  active: ref.watch(ambienceProvider).playing,
                  child: const Icon(Icons.music_note_outlined, size: 21),
                ),
              ),
              const SizedBox(width: 6),
              Consumer(
                builder: (context, ref, _) => _RoundButton(
                  tooltip: l10n.textSize,
                  onTap: () => showReaderAppearanceSheet(context),
                  child: Text('Aa', style: fraunces(16)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const SizedBox(width: 52),
              Expanded(
                child: Center(
                  child: _Pill(
                    onTap: onPickBook,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: inter(16, weight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.expand_more_rounded, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
              Tooltip(
                message: l10n.offline,
                child: _Pill(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(translation, style: inter(13, weight: FontWeight.w600)),
                      const SizedBox(width: 4),
                      const Icon(Icons.offline_pin_rounded, size: 15, color: JColors.offlineGreen),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pastille arrondie de l'en-tête (livre et chapitre, traduction).
class _Pill extends StatelessWidget {
  const _Pill({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = ReaderPalette.of(context);
    return Material(
      color: p.surface,
      shape: StadiumBorder(side: BorderSide(color: p.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 42),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(widthFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.tooltip, required this.onTap, required this.child, this.active = false});

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = ReaderPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? p.accentSurface : p.surface,
        shape: CircleBorder(side: BorderSide(color: active ? p.accent : p.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: IconTheme.merge(
            data: IconThemeData(color: active ? p.accent : null),
            child: SizedBox.square(dimension: 44, child: Center(child: child)),
          ),
        ),
      ),
    );
  }
}

class _ChapterView extends ConsumerWidget {
  const _ChapterView({
    required this.chapterRef,
    required this.title,
    required this.chapterCount,
    required this.controller,
    required this.verseKeys,
    required this.readingVerse,
    required this.selection,
    required this.onToggle,
    required this.onPrevious,
    required this.onNext,
  });

  final ChapterRef chapterRef;
  final String title;
  final int chapterCount;
  final ScrollController controller;
  final Map<int, GlobalKey> verseKeys;
  final int? readingVerse;
  final Set<VerseRef> selection;
  final ValueChanged<VerseRef> onToggle;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ReaderPalette.of(context);
    final l10n = L10n.of(context);
    final versesAsync = ref.watch(chapterVersesProvider(chapterRef));
    final scale = ref.watch(readerTextScaleProvider);
    final appearance = ref.watch(readerAppearanceProvider);
    final isRead = ref.watch(readChaptersProvider).contains(chapterRef);
    final highlights = ref.watch(highlightsProvider);
    final notes = ref.watch(notesProvider);
    final favorites = ref.watch(favoritesProvider);

    return versesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => _Centered(text: '${l10n.errorGeneric}\n$e'),
      data: (verses) => ListView.builder(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(12, 20, 12, 56),
        itemCount: verses.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: fraunces(34, height: 1.1, color: p.text)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(l10n.chapterOf(chapterRef.chapter, chapterCount), style: inter(14, color: p.muted)),
                      if (isRead) ...[
                        const SizedBox(width: 10),
                        Icon(Icons.check_circle_rounded, size: 16, color: p.accent),
                        const SizedBox(width: 4),
                        Text(
                          l10n.chapterRead,
                          style: inter(14, weight: FontWeight.w600, color: p.accent),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          }
          if (i == verses.length + 1) {
            return Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Column(
                children: [
                  _ReadToggle(read: isRead, onTap: () => ref.read(readChaptersProvider.notifier).toggle(chapterRef)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _ChapterNavButton(
                        icon: Icons.chevron_left_rounded,
                        label: l10n.previousChapter,
                        onTap: onPrevious,
                      ),
                      const Spacer(),
                      _ChapterNavButton(
                        icon: Icons.chevron_right_rounded,
                        label: l10n.nextChapter,
                        onTap: onNext,
                        trailing: true,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
          final v = verses[i - 1];
          return _VerseTile(
            key: verseKeys.putIfAbsent(v.number, GlobalKey.new),
            verse: v,
            reading: readingVerse == v.number,
            appearance: appearance,
            scale: scale,
            highlight: highlights[v.ref],
            hasNote: notes.containsKey(v.ref),
            isFavorite: favorites.contains(v.ref),
            selected: selection.contains(v.ref),
            onTap: () => onToggle(v.ref),
            onOpenNote: () => showNoteSheet(context, v.ref),
          );
        },
      ),
    );
  }
}

class _VerseTile extends StatelessWidget {
  const _VerseTile({
    super.key,
    required this.verse,
    required this.reading,
    required this.appearance,
    required this.scale,
    required this.highlight,
    required this.hasNote,
    required this.isFavorite,
    required this.selected,
    required this.onTap,
    required this.onOpenNote,
  });

  final Verse verse;
  final bool reading;
  final ReaderAppearanceState appearance;
  final double scale;
  final HighlightColor? highlight;
  final bool hasNote;
  final bool isFavorite;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onOpenNote;

  @override
  Widget build(BuildContext context) {
    final p = ReaderPalette.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? p.accent.withValues(alpha: 0.28)
                : (reading ? p.accent.withValues(alpha: 0.10) : p.highlight(highlight)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? p.accent : (reading ? p.accentBorder : Colors.transparent),
              width: 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 26 * scale,
                child: Padding(
                  padding: EdgeInsets.only(top: 6 * scale),
                  child: Text(
                    '${verse.number}',
                    style: inter(13 * scale, weight: FontWeight.w500, color: p.muted),
                  ),
                ),
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: verse.text),
                      if (isFavorite)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Icon(
                              Icons.star_rounded,
                              size: 16 * scale,
                              color: p.accent,
                              semanticLabel: L10n.of(context).isFavorite,
                            ),
                          ),
                        ),
                      if (hasNote)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: InkResponse(
                            onTap: onOpenNote,
                            radius: 20,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
                              child: Icon(
                                Icons.sticky_note_2_outlined,
                                size: 17 * scale,
                                color: p.accent,
                                semanticLabel: L10n.of(context).hasNote,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  style: verseTextStyle(appearance, scale, p.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Barre de lecture à voix haute : verset lu, vitesse, lecture ou pause, ambiance, arrêt.
class _ReadAloudBar extends ConsumerWidget {
  const _ReadAloudBar({required this.label, required this.state});

  final String label;
  final ReadAloudState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ReaderPalette.of(context);
    final l10n = L10n.of(context);
    final reader = ref.read(readAloudProvider.notifier);
    final music = ref.watch(ambienceProvider).playing;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          Material(
            color: p.accent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: state.playing ? reader.pause : reader.resume,
              child: SizedBox.square(
                dimension: 48,
                child: Icon(
                  state.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: p.onAccent,
                  size: 28,
                  semanticLabel: state.playing ? l10n.pause : l10n.play,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: inter(14, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(l10n.readingVerse(state.verse), style: inter(12.5, color: p.muted)),
              ],
            ),
          ),
          Tooltip(
            message: l10n.playbackSpeed,
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: p.text, minimumSize: const Size(48, 44)),
              onPressed: reader.cycleSpeed,
              child: Text('${state.speed.toStringAsFixed(state.speed == 1 ? 1 : 2)}×'),
            ),
          ),
          IconButton(
            tooltip: l10n.ambience,
            onPressed: () => showAmbienceSheet(context),
            icon: Icon(Icons.music_note_outlined, color: music ? p.accent : p.muted),
          ),
          IconButton(
            tooltip: l10n.stopReading,
            onPressed: reader.stop,
            icon: Icon(Icons.close_rounded, color: p.text),
          ),
        ],
      ),
    );
  }
}

/// « Marquer comme lu » / « Lu » au bas du chapitre.
class _ReadToggle extends StatelessWidget {
  const _ReadToggle({required this.read, required this.onTap});

  final bool read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = ReaderPalette.of(context);
    final l10n = L10n.of(context);
    return Semantics(
      button: true,
      toggled: read,
      child: Material(
        color: read ? p.accentSurface : p.surface,
        shape: StadiumBorder(side: BorderSide(color: read ? p.accent : p.border)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  read ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: p.accent,
                ),
                const SizedBox(width: 8),
                Text(
                  read ? l10n.chapterRead : l10n.markChapterRead,
                  style: inter(14, weight: FontWeight.w600, color: p.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChapterNavButton extends StatelessWidget {
  const _ChapterNavButton({required this.icon, required this.label, required this.onTap, this.trailing = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool trailing;

  @override
  Widget build(BuildContext context) {
    final p = ReaderPalette.of(context);
    if (onTap == null) return const SizedBox.shrink();
    final children = [
      Icon(icon, size: 20),
      const SizedBox(width: 4),
      Text(label, style: inter(14, weight: FontWeight.w500)),
    ];
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: p.muted, minimumSize: const Size(44, 44)),
      child: Row(mainAxisSize: MainAxisSize.min, children: trailing ? children.reversed.toList() : children),
    );
  }
}

class _SelectionPanel extends ConsumerWidget {
  const _SelectionPanel({required this.label, required this.selection, required this.current, required this.onDone});

  final String label;
  final HighlightColor? current;
  final List<VerseRef> selection;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ReaderPalette.of(context);
    final l10n = L10n.of(context);
    final highlights = ref.read(highlightsProvider.notifier);
    final allFavorite = selection.every(ref.watch(favoritesProvider).contains);
    final swatches = [
      (HighlightColor.gold, const Color(0xFFF2B544), l10n.highlightGold),
      (HighlightColor.blue, const Color(0xFF7FA8F5), l10n.highlightBlue),
      (HighlightColor.rose, const Color(0xFFE58FA8), l10n.highlightRose),
      (HighlightColor.green, const Color(0xFF7CC6A0), l10n.highlightGreen),
    ];

    Future<void> copy() async {
      final repo = await ref.read(bibleRepositoryProvider.future);
      final sorted = [...selection]..sort((a, b) => a.verse.compareTo(b.verse));
      final text = sorted.map((r) => repo.verse(r)?.text ?? '').join(' ');
      await Clipboard.setData(ClipboardData(text: '« $text » — $label'));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.copied)));
        onDone();
      }
    }

    Future<void> share() async {
      final repo = await ref.read(bibleRepositoryProvider.future);
      final sorted = [...selection]..sort((a, b) => a.verse.compareTo(b.verse));
      final text = sorted.map((r) => repo.verse(r)?.text ?? '').join(' ');
      if (!context.mounted) return;
      onDone();
      await showShareSheet(context, ShareContent(eyebrow: l10n.shareEyebrowWord, body: text, reference: label));
    }

    void toggleFavorite() {
      ref.read(favoritesProvider.notifier).toggle(selection);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(allFavorite ? l10n.favoriteRemoved : l10n.favoriteAdded)));
      onDone();
    }

    void meditate() {
      final sorted = [...selection]..sort((a, b) => a.verse.compareTo(b.verse));
      final first = sorted.first;
      // Une sélection discontinue est méditée comme un passage continu.
      final last = sorted.last.verse;
      onDone();
      context.push(
        '/meditation/new?${MeditationStart(bookId: first.bookId, chapter: first.chapter, verseStart: first.verse, verseEnd: last == first.verse ? null : last).toQuery()}',
      );
    }

    void editNote() {
      final first = ([...selection]..sort((a, b) => a.verse.compareTo(b.verse))).first;
      onDone();
      showNoteSheet(context, first);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: p.border, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(width: 6),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: label,
                        style: inter(16, weight: FontWeight.w700),
                      ),
                      TextSpan(text: ' — ${l10n.selectedVerses(selection.length)}'),
                    ],
                  ),
                  style: inter(16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onDone,
                icon: Icon(Icons.close_rounded, color: p.text),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (color, swatch, tip) in swatches)
                _Swatch(
                  color: swatch,
                  tooltip: tip,
                  selected: current == color,
                  onTap: () {
                    highlights.set(selection, current == color ? null : color);
                    onDone();
                  },
                ),
              _Swatch(
                tooltip: l10n.removeHighlight,
                selected: false,
                onTap: () {
                  highlights.set(selection, null);
                  onDone();
                },
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
          Row(
            children: [
              _ActionButton(icon: Icons.headphones_outlined, label: l10n.meditate, accent: true, onTap: meditate),
              _ActionButton(
                icon: allFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                label: l10n.favorite,
                accent: allFavorite,
                onTap: toggleFavorite,
              ),
              _ActionButton(icon: Icons.edit_note_rounded, label: l10n.note, onTap: editNote),
              _ActionButton(icon: Icons.copy_rounded, label: l10n.copy, onTap: copy),
              _ActionButton(icon: Icons.share_outlined, label: l10n.share, onTap: share),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pastille de couleur de surlignage ; sans [color], elle efface le surlignage.
class _Swatch extends StatelessWidget {
  const _Swatch({this.color, required this.tooltip, required this.selected, required this.onTap});

  final Color? color;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = ReaderPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        child: InkResponse(
          radius: 26,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? p.text : (color == null ? p.border : Colors.transparent),
                  width: 2,
                ),
              ),
              child: color == null
                  ? Icon(Icons.format_color_reset_outlined, size: 18, color: p.muted)
                  : selected
                  ? Icon(Icons.check_rounded, size: 22, color: p.onAccent)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label, required this.onTap, this.accent = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final p = ReaderPalette.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: p.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: p.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  Icon(icon, size: 22, color: accent ? p.accent : p.text),
                  const SizedBox(height: 6),
                  Text(label, style: inter(12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = ReaderPalette.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: inter(15, color: p.muted),
        ),
      ),
    );
  }
}
