import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/onboarding_screens.dart';
import '../bible_providers.dart';
import '../data/bible_models.dart';
import 'book_picker_sheet.dart';

/// Accueil de l'onglet Bible : reprendre la lecture, puis les livres de
/// l'Ancien et du Nouveau Testament, sans menu à dérouler.
class BibleHomeScreen extends ConsumerStatefulWidget {
  const BibleHomeScreen({super.key});

  @override
  ConsumerState<BibleHomeScreen> createState() => _BibleHomeScreenState();
}

class _BibleHomeScreenState extends ConsumerState<BibleHomeScreen> {
  Book? _book;
  bool? _newTestament;

  void _read(int bookId, int chapter) {
    ref.read(readerPositionProvider.notifier).open(bookId, chapter);
    setState(() => _book = null);
    context.go('/bible/read');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final repoAsync = ref.watch(bibleRepositoryProvider);
    final pos = ref.watch(readerPositionProvider);
    final book = _book;

    return PopScope(
      canPop: book == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _book = null);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: repoAsync.when(
            loading: () => Center(
              child: Text(l10n.loadingBible, style: inter(15, color: JColors.textMuted)),
            ),
            error: (e, _) => Center(child: Text('${l10n.errorGeneric}\n$e', textAlign: TextAlign.center)),
            data: (repo) {
              final current = repo.book(pos.bookId);
              final newTestament = _newTestament ?? current.isNewTestament;
              final top = _TopBar(onSearch: () => context.push('/bible/search'));

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: book == null
                    ? BooksGrid(
                        key: const ValueKey('books'),
                        header: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            top,
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                              child: _ContinueCard(
                                book: current,
                                chapter: pos.chapter,
                                onTap: () => context.go('/bible/read'),
                              ),
                            ),
                          ],
                        ),
                        books: repo.books.where((b) => b.isNewTestament == newTestament).toList(),
                        newTestament: newTestament,
                        currentBookId: pos.bookId,
                        onTestament: (nt) => setState(() => _newTestament = nt),
                        onBook: (b) => b.chapterCount == 1 ? _read(b.id, 1) : setState(() => _book = b),
                      )
                    : ChaptersGrid(
                        key: ValueKey(book.id),
                        header: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            top,
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 0, 20, 4),
                              child: Row(
                                children: [
                                  IconButton(
                                    tooltip: l10n.chooseBook,
                                    icon: const Icon(Icons.arrow_back_rounded),
                                    onPressed: () => setState(() => _book = null),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      book.name(Localizations.localeOf(context)),
                                      style: fraunces(28, height: 1.15),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        book: book,
                        currentChapter: pos.bookId == book.id ? pos.chapter : null,
                        onChapter: (c) => _read(book.id, c),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 12),
      child: Row(
        children: [
          const JerichoLogo(size: 22),
          const Spacer(),
          _CircleButton(tooltip: l10n.search, icon: Icons.search_rounded, onTap: onSearch),
          const SizedBox(width: 8),
          _CircleButton(tooltip: l10n.plansTitle, icon: Icons.event_note_outlined, onTap: () => context.push('/plans')),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.tooltip, required this.icon, required this.onTap});

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: JColors.surface,
      shape: const CircleBorder(side: BorderSide(color: JColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(dimension: 44, child: Icon(icon, size: 22)),
      ),
    ),
  );
}

/// « Continuer la lecture » : vignette, livre, chapitre et avancée dans le livre.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.book, required this.chapter, required this.onTap});

  final Book book;
  final int chapter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final name = book.name(Localizations.localeOf(context));
    final progress = chapter / book.chapterCount;
    return Material(
      color: JColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: JColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 86,
                  height: 86,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const DawnIllustration(DawnArt.card),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(name, maxLines: 1, style: fraunces(16, weight: FontWeight.w600)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.continueReading,
                      style: inter(12, weight: FontWeight.w600, letterSpacing: 1.2, color: JColors.amber),
                    ),
                    const SizedBox(height: 4),
                    Text('$name $chapter', style: fraunces(20, weight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: JColors.border,
                              color: JColors.amber,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text('${(progress * 100).round()} %', style: inter(13, color: JColors.textMuted)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
