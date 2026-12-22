import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/bible_models.dart';

/// Feuille en deux temps : on choisit le livre, puis le chapitre.
Future<void> showBookPicker(
  BuildContext context,
  List<Book> books,
  void Function(int bookId, int chapter) onPicked,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scroll) => _BookPicker(books: books, scroll: scroll, onPicked: onPicked),
    ),
  );
}

class _BookPicker extends StatefulWidget {
  const _BookPicker({required this.books, required this.scroll, required this.onPicked});

  final List<Book> books;
  final ScrollController scroll;
  final void Function(int bookId, int chapter) onPicked;

  @override
  State<_BookPicker> createState() => _BookPickerState();
}

class _BookPickerState extends State<_BookPicker> {
  Book? _book;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final book = _book;

    if (book != null) {
      return Column(
        children: [
          ListTile(
            leading: IconButton(
              tooltip: l10n.chooseBook,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => setState(() => _book = null),
            ),
            title: Text(book.name(locale), style: fraunces(22)),
            subtitle: Text(l10n.chaptersCount(book.chapterCount), style: inter(13, color: JColors.textMuted)),
          ),
          Expanded(
            child: GridView.builder(
              controller: widget.scroll,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 64,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: book.chapterCount,
              itemBuilder: (context, i) => Material(
                color: JColors.surfaceHigh,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onPicked(book.id, i + 1);
                  },
                  child: Center(child: Text('${i + 1}', style: inter(16, weight: FontWeight.w600))),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final ot = widget.books.where((b) => !b.isNewTestament).toList();
    final nt = widget.books.where((b) => b.isNewTestament).toList();
    return CustomScrollView(
      controller: widget.scroll,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(l10n.chooseBook, style: fraunces(24)),
          ),
        ),
        for (final (title, list) in [(l10n.oldTestament, ot), (l10n.newTestament, nt)]) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Text(title.toUpperCase(), style: inter(12, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber)),
            ),
          ),
          SliverList.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final b = list[i];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(b.name(locale), style: inter(16, weight: FontWeight.w500)),
                trailing: Text('${b.chapterCount}', style: inter(13, color: JColors.textMuted)),
                onTap: () {
                  if (b.chapterCount == 1) {
                    Navigator.of(context).pop();
                    widget.onPicked(b.id, 1);
                  } else {
                    setState(() => _book = b);
                  }
                },
              );
            },
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}
