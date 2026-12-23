import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../meditate/data/meditation.dart';
import '../../share/share_card.dart';
import '../bible_providers.dart';
import '../data/bible_models.dart';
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

  void _goTo(void Function() move) {
    move();
    setState(_selection.clear);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final repoAsync = ref.watch(bibleRepositoryProvider);

    return Scaffold(
      body: SafeArea(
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
                  onPickBook: () => showBookPicker(context, repo.books, (b, c) => _goTo(() => position.open(b, c))),
                  onSearch: () => context.push('/bible/search'),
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
                      controller: _scroll,
                      selection: _selection,
                      onToggle: (r) => setState(() => _selection.contains(r) ? _selection.remove(r) : _selection.add(r)),
                      onPrevious: pos.bookId == 1 && pos.chapter == 1 ? null : () => _goTo(() => position.previous(repo.books)),
                      onNext: pos.bookId == repo.books.length && pos.chapter == book.chapterCount
                          ? null
                          : () => _goTo(() => position.next(repo.books)),
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: _selection.isEmpty
                      ? const SizedBox(width: double.infinity)
                      : _SelectionPanel(
                          label: _selectionLabel(book.name(Localizations.localeOf(context)), pos.chapter),
                          selection: _selection.toList(),
                          onDone: () => setState(_selection.clear),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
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
  const _ReaderHeader({required this.title, required this.onPickBook, required this.onSearch});

  final String title;
  final VoidCallback onPickBook;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF1D1F30)))),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: JColors.surface,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onPickBook,
                child: SizedBox(
                  height: 44,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Flexible(child: Text(title, style: fraunces(18), overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 6),
                        const Icon(Icons.expand_more_rounded, size: 20, color: JColors.textMuted),
                        const Spacer(),
                        const Icon(Icons.check_rounded, size: 16, color: JColors.offlineGreen),
                        const SizedBox(width: 4),
                        Text(l10n.offline, style: inter(12, color: JColors.offlineGreen)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Consumer(
            builder: (context, ref, _) => _SquareButton(
              tooltip: l10n.textSize,
              onTap: ref.read(readerTextScaleProvider.notifier).cycle,
              child: Text('Aa', style: fraunces(17)),
            ),
          ),
          const SizedBox(width: 8),
          _SquareButton(
            tooltip: l10n.plansTitle,
            onTap: () => context.push('/plans'),
            child: const Icon(Icons.event_note_rounded, size: 22),
          ),
          const SizedBox(width: 8),
          _SquareButton(
            tooltip: l10n.search,
            onTap: onSearch,
            child: const Icon(Icons.search_rounded, size: 22),
          ),
        ],
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.tooltip, required this.onTap, required this.child});

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Material(
          color: JColors.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox.square(dimension: 44, child: Center(child: child)),
          ),
        ),
      );
}

class _ChapterView extends ConsumerWidget {
  const _ChapterView({
    required this.chapterRef,
    required this.controller,
    required this.selection,
    required this.onToggle,
    required this.onPrevious,
    required this.onNext,
  });

  final ChapterRef chapterRef;
  final ScrollController controller;
  final Set<VerseRef> selection;
  final ValueChanged<VerseRef> onToggle;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final versesAsync = ref.watch(chapterVersesProvider(chapterRef));
    final scale = ref.watch(readerTextScaleProvider);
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
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
              child: Text('${l10n.chapter.toUpperCase()} ${chapterRef.chapter}',
                  style: inter(12, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber)),
            );
          }
          if (i == verses.length + 1) {
            return Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Row(
                children: [
                  _ChapterNavButton(icon: Icons.chevron_left_rounded, label: l10n.previousChapter, onTap: onPrevious),
                  const Spacer(),
                  _ChapterNavButton(icon: Icons.chevron_right_rounded, label: l10n.nextChapter, onTap: onNext, trailing: true),
                ],
              ),
            );
          }
          final v = verses[i - 1];
          return _VerseTile(
            verse: v,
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
    required this.verse,
    required this.scale,
    required this.highlight,
    required this.hasNote,
    required this.isFavorite,
    required this.selected,
    required this.onTap,
    required this.onOpenNote,
  });

  final Verse verse;
  final double scale;
  final HighlightColor? highlight;
  final bool hasNote;
  final bool isFavorite;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onOpenNote;

  @override
  Widget build(BuildContext context) {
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
            color: highlightTint(highlight),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? JColors.amber : Colors.transparent),
          ),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                text: '${verse.number}  ',
                style: inter(11 * scale, weight: FontWeight.w600, color: JColors.amber),
              ),
              TextSpan(text: verse.text),
              if (isFavorite)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Icon(Icons.star_rounded, size: 16 * scale, color: JColors.amber,
                        semanticLabel: L10n.of(context).isFavorite),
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
                      child: Icon(Icons.sticky_note_2_outlined, size: 17 * scale, color: JColors.amber,
                          semanticLabel: L10n.of(context).hasNote),
                    ),
                  ),
                ),
            ]),
            style: fraunces(19 * scale, weight: FontWeight.w400, height: 1.6),
          ),
        ),
      ),
    );
  }
}

Color highlightTint(HighlightColor? c) => switch (c) {
      HighlightColor.gold => JColors.highlightGold,
      HighlightColor.blue => JColors.highlightBlue,
      HighlightColor.rose => JColors.highlightRose,
      HighlightColor.green => JColors.highlightGreen,
      null => Colors.transparent,
    };

class _ChapterNavButton extends StatelessWidget {
  const _ChapterNavButton({required this.icon, required this.label, required this.onTap, this.trailing = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool trailing;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return const SizedBox.shrink();
    final children = [
      Icon(icon, size: 20),
      const SizedBox(width: 4),
      Text(label, style: inter(14, weight: FontWeight.w500)),
    ];
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: JColors.textMuted, minimumSize: const Size(44, 44)),
      child: Row(mainAxisSize: MainAxisSize.min, children: trailing ? children.reversed.toList() : children),
    );
  }
}

class _SelectionPanel extends ConsumerWidget {
  const _SelectionPanel({required this.label, required this.selection, required this.onDone});

  final String label;
  final List<VerseRef> selection;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      context.push('/meditation/new?${MeditationStart(
        bookId: first.bookId,
        chapter: first.chapter,
        verseStart: first.verse,
        verseEnd: last == first.verse ? null : last,
      ).toQuery()}');
    }

    void editNote() {
      final first = ([...selection]..sort((a, b) => a.verse.compareTo(b.verse))).first;
      onDone();
      showNoteSheet(context, first);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: const BoxDecoration(
        color: JColors.surface,
        border: Border(top: BorderSide(color: JColors.border)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: inter(14, weight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
              for (final (color, swatch, tip) in swatches)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Tooltip(
                    message: tip,
                    child: InkResponse(
                      radius: 22,
                      onTap: () {
                        highlights.set(selection, color);
                        onDone();
                      },
                      child: SizedBox.square(
                        dimension: 36,
                        child: Center(
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(color: swatch, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Tooltip(
                message: l10n.removeHighlight,
                child: IconButton(
                  onPressed: () {
                    highlights.set(selection, null);
                    onDone();
                  },
                  icon: const Icon(Icons.format_color_reset_outlined, size: 20, color: JColors.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ActionButton(icon: Icons.auto_awesome_outlined, label: l10n.meditate, accent: true, onTap: meditate),
              _ActionButton(
                icon: allFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                label: l10n.favorite,
                accent: allFavorite,
                onTap: toggleFavorite,
              ),
              _ActionButton(icon: Icons.edit_note_rounded, label: l10n.note, onTap: editNote),
              _ActionButton(icon: Icons.copy_rounded, label: l10n.copy, onTap: copy),
              _ActionButton(icon: Icons.ios_share_rounded, label: l10n.share, onTap: share),
            ],
          ),
        ],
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
  Widget build(BuildContext context) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: JColors.surfaceHigh,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Icon(icon, size: 20, color: accent ? JColors.amber : JColors.text),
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

class _Centered extends StatelessWidget {
  const _Centered({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(text, textAlign: TextAlign.center, style: inter(15, color: JColors.textMuted)),
        ),
      );
}
