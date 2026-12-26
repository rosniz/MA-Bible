import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../bible_providers.dart';
import '../data/bible_models.dart';

/// Choix du livre puis du chapitre, en plein écran : onglets Ancien / Nouveau
/// Testament, livres en grille, puis chapitres en grille.
Future<void> showBookPicker(
  BuildContext context,
  List<Book> books,
  void Function(int bookId, int chapter) onPicked, {
  ChapterRef? current,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _BookPicker(books: books, current: current, onPicked: onPicked),
    ),
  );
}

class _BookPicker extends StatefulWidget {
  const _BookPicker({required this.books, required this.current, required this.onPicked});

  final List<Book> books;
  final ChapterRef? current;
  final void Function(int bookId, int chapter) onPicked;

  @override
  State<_BookPicker> createState() => _BookPickerState();
}

class _BookPickerState extends State<_BookPicker> {
  Book? _book;
  late bool _newTestament = widget.current == null ? false : _bookById(widget.current!.bookId)?.isNewTestament ?? false;

  Book? _bookById(int id) => widget.books.where((b) => b.id == id).firstOrNull;

  void _pick(Book book, int chapter) {
    Navigator.of(context).pop();
    widget.onPicked(book.id, chapter);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final book = _book;

    return PopScope(
      canPop: book == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _book = null);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: book == null
              ? IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : IconButton(
                  tooltip: l10n.chooseBook,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => setState(() => _book = null),
                ),
          title: Text(book == null ? l10n.chooseBook : book.name(locale), style: fraunces(22)),
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: book == null
              ? BooksGrid(
                  key: const ValueKey('books'),
                  books: widget.books.where((b) => b.isNewTestament == _newTestament).toList(),
                  newTestament: _newTestament,
                  currentBookId: widget.current?.bookId,
                  onTestament: (nt) => setState(() => _newTestament = nt),
                  onBook: (b) => b.chapterCount == 1 ? _pick(b, 1) : setState(() => _book = b),
                )
              : ChaptersGrid(
                  key: ValueKey(book.id),
                  book: book,
                  currentChapter: widget.current?.bookId == book.id ? widget.current!.chapter : null,
                  onChapter: (c) => _pick(book, c),
                ),
        ),
      ),
    );
  }
}

/// Onglets Ancien / Nouveau Testament et grille des livres.
class BooksGrid extends ConsumerWidget {
  const BooksGrid({
    super.key,
    this.header,
    required this.books,
    required this.newTestament,
    required this.currentBookId,
    required this.onTestament,
    required this.onBook,
  });

  /// Contenu affiché au-dessus des onglets (accueil de la Bible).
  final Widget? header;
  final List<Book> books;
  final bool newTestament;
  final int? currentBookId;
  final ValueChanged<bool> onTestament;
  final ValueChanged<Book> onBook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    // Chapitres lus par livre.
    final readByBook = <int, int>{};
    for (final c in ref.watch(readChaptersProvider)) {
      readByBook[c.bookId] = (readByBook[c.bookId] ?? 0) + 1;
    }
    return CustomScrollView(
      slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          sliver: SliverToBoxAdapter(
            child: _TestamentTabs(
              labels: (l10n.oldTestament, l10n.newTestament),
              newTestament: newTestament,
              onChanged: onTestament,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 130,
              mainAxisExtent: 90,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: books.length,
            itemBuilder: (context, i) {
              final b = books[i];
              final current = b.id == currentBookId;
              return Material(
                color: current ? JColors.amberSurface : JColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: current ? JColors.amber : JColors.border),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onBook(b),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BookName(b.name(locale)),
                        const SizedBox(height: 4),
                        _BookProgress(read: readByBook[b.id] ?? 0, total: b.chapterCount),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Deux onglets en pastille, comme sur la maquette « Rechercher | Explorer ».
class _TestamentTabs extends StatelessWidget {
  const _TestamentTabs({required this.labels, required this.newTestament, required this.onChanged});

  final (String, String) labels;
  final bool newTestament;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: JColors.surface,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: JColors.border),
    ),
    child: Row(
      children: [
        for (final (nt, label) in [(false, labels.$1), (true, labels.$2)])
          Expanded(
            child: Semantics(
              button: true,
              selected: nt == newTestament,
              child: GestureDetector(
                onTap: () => onChanged(nt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: nt == newTestament ? JColors.amber : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: inter(
                      14,
                      weight: FontWeight.w600,
                      color: nt == newTestament ? JColors.onAmber : JColors.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Grille des chapitres d'un livre.
class ChaptersGrid extends ConsumerWidget {
  const ChaptersGrid({
    super.key,
    this.header,
    required this.book,
    required this.currentChapter,
    required this.onChapter,
  });

  /// Contenu affiché au-dessus de la grille (accueil de la Bible).
  final Widget? header;
  final Book book;
  final int? currentChapter;
  final ValueChanged<int> onChapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final read = {
      for (final c in ref.watch(readChaptersProvider))
        if (c.bookId == book.id) c.chapter,
    };
    return CustomScrollView(
      slivers: [
        if (header != null) SliverToBoxAdapter(child: header),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          sliver: SliverToBoxAdapter(
            child: Text(
              read.isEmpty
                  ? l10n.chaptersCount(book.chapterCount)
                  : l10n.chaptersReadOf(read.length, book.chapterCount),
              style: inter(14, color: JColors.textMuted),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 68,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: book.chapterCount,
            itemBuilder: (context, i) {
              final current = i + 1 == currentChapter;
              final done = read.contains(i + 1);
              return Semantics(
                label: done ? l10n.chapterReadLabel(i + 1) : null,
                child: Material(
                  color: current ? JColors.amber : (done ? JColors.amberSurface : JColors.surface),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: current || done ? JColors.amber : JColors.border),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onChapter(i + 1),
                    child: Stack(
                      children: [
                        Center(
                          child: Text(
                            '${i + 1}',
                            style: inter(17, weight: FontWeight.w600, color: current ? JColors.onAmber : JColors.text),
                          ),
                        ),
                        if (done)
                          Positioned(
                            top: 5,
                            right: 5,
                            child: Icon(
                              Icons.check_circle_rounded,
                              size: 13,
                              color: current ? JColors.onAmber : JColors.amber,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Avancée dans un livre : « 12/50 » et une fine barre, ou « Lu » quand tout est lu.
class _BookProgress extends StatelessWidget {
  const _BookProgress({required this.read, required this.total});

  final int read;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    if (read == 0) return Text(l10n.chaptersCount(total), style: inter(11, color: JColors.textMuted));
    if (read >= total) {
      return Row(
        children: [
          const Icon(Icons.check_circle_rounded, size: 13, color: JColors.amber),
          const SizedBox(width: 4),
          Text(
            l10n.bookRead,
            style: inter(11, weight: FontWeight.w600, color: JColors.amber),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$read/$total', style: inter(11, color: JColors.textMuted)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: read / total,
            minHeight: 3,
            color: JColors.amber,
            backgroundColor: JColors.border,
          ),
        ),
      ],
    );
  }
}

/// Nom d'un livre sur deux lignes au plus, sans couper un mot : si le mot le
/// plus long ne tient pas dans la case, le texte est réduit.
class _BookName extends StatelessWidget {
  const _BookName(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      var size = 15.0;
      final longest = name.split(' ').reduce((a, b) => a.length >= b.length ? a : b);
      final painter = TextPainter(
        text: TextSpan(
          text: longest,
          style: fraunces(size, weight: FontWeight.w600),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      if (painter.width > constraints.maxWidth) size = (size * constraints.maxWidth / painter.width).clamp(10.0, size);
      painter.dispose();
      return Text(
        name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: fraunces(size, weight: FontWeight.w600, height: 1.12),
      );
    },
  );
}
