import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../bible_providers.dart';
import '../data/bible_models.dart';
import '../data/bible_repository.dart';

/// Mes versets : les favoris et les notes, pour les relire et y revenir.
class MyVersesScreen extends ConsumerStatefulWidget {
  const MyVersesScreen({super.key});

  @override
  ConsumerState<MyVersesScreen> createState() => _MyVersesScreenState();
}

class _MyVersesScreenState extends ConsumerState<MyVersesScreen> {
  int _tab = 0;

  void _open(VerseRef r) {
    ref.read(readerPositionProvider.notifier).open(r.bookId, r.chapter);
    context.go('/bible/read');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final repo = ref.watch(bibleRepositoryProvider).value;
    final favorites = ref.watch(favoritesProvider).toList();
    final notes = ref.watch(notesProvider);
    final noteRefs = notes.keys.toList()
      ..sort(
        (a, b) => a.bookId != b.bookId
            ? a.bookId - b.bookId
            : (a.chapter != b.chapter ? a.chapter - b.chapter : a.verse - b.verse),
      );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myVerses, style: fraunces(22))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                for (final (i, (icon, label)) in [
                  (Icons.star_rounded, '${l10n.statFavorites} (${favorites.length})'),
                  (Icons.sticky_note_2_rounded, '${l10n.statNotes} (${notes.length})'),
                ].indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Material(
                      color: _tab == i ? JColors.amber : JColors.surface,
                      shape: StadiumBorder(side: BorderSide(color: _tab == i ? JColors.amber : JColors.border)),
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: () => setState(() => _tab = i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(icon, size: 17, color: _tab == i ? JColors.onAmber : JColors.text),
                              const SizedBox(width: 6),
                              Text(
                                label,
                                style: inter(
                                  14,
                                  weight: FontWeight.w600,
                                  color: _tab == i ? JColors.onAmber : JColors.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: repo == null
                ? const Center(child: CircularProgressIndicator())
                : _tab == 0
                ? _List(
                    empty: l10n.favoritesEmpty,
                    children: [
                      for (final r in favorites)
                        _VerseCard(
                          key: ValueKey(('fav', r)),
                          reference: _reference(repo, r, context),
                          text: repo.verse(r)?.text ?? '',
                          onTap: () => _open(r),
                          trailing: IconButton(
                            tooltip: l10n.removeFavorite,
                            icon: const Icon(Icons.star_rounded, color: JColors.amber),
                            onPressed: () => _removeFavorite(r),
                          ),
                        ),
                    ],
                  )
                : _List(
                    empty: l10n.notesEmpty,
                    children: [
                      for (final r in noteRefs)
                        _VerseCard(
                          key: ValueKey(('note', r)),
                          reference: _reference(repo, r, context),
                          text: repo.verse(r)?.text ?? '',
                          note: notes[r],
                          onTap: () => _open(r),
                          trailing: IconButton(
                            tooltip: l10n.deleteNote,
                            icon: const Icon(Icons.delete_outline_rounded, color: JColors.textMuted),
                            onPressed: () => _removeNote(r, notes[r]!),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _reference(BibleRepository repo, VerseRef r, BuildContext context) =>
      '${repo.book(r.bookId).name(Localizations.localeOf(context))} ${r.chapter}:${r.verse}';

  void _removeFavorite(VerseRef r) {
    final l10n = L10n.of(context);
    ref.read(favoritesProvider.notifier).toggle([r]);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.favoriteRemoved),
          action: SnackBarAction(label: l10n.undo, onPressed: () => ref.read(favoritesProvider.notifier).toggle([r])),
        ),
      );
  }

  void _removeNote(VerseRef r, String body) {
    final l10n = L10n.of(context);
    ref.read(notesProvider.notifier).set(r, null);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.noteDeleted),
          action: SnackBarAction(label: l10n.undo, onPressed: () => ref.read(notesProvider.notifier).set(r, body)),
        ),
      );
  }
}

class _List extends StatelessWidget {
  const _List({required this.empty, required this.children});

  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            empty,
            textAlign: TextAlign.center,
            style: inter(15, color: JColors.textMuted, height: 1.5),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => children[i],
    );
  }
}

class _VerseCard extends StatelessWidget {
  const _VerseCard({
    super.key,
    required this.reference,
    required this.text,
    required this.onTap,
    required this.trailing,
    this.note,
  });

  final String reference;
  final String text;
  final String? note;
  final VoidCallback onTap;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Material(
    color: JColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: JColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    reference,
                    style: inter(14, weight: FontWeight.w600, color: JColors.amber),
                  ),
                ),
                trailing,
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                text,
                maxLines: note == null ? 6 : 2,
                overflow: TextOverflow.ellipsis,
                style: fraunces(
                  note == null ? 17 : 14,
                  weight: FontWeight.w400,
                  height: 1.5,
                  color: note == null ? JColors.text : JColors.textMuted,
                ),
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: JColors.amberSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: JColors.amberBorder),
                ),
                child: Text(note!, style: inter(14, height: 1.45)),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
