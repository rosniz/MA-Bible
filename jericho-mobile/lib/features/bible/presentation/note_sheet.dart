import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../bible_providers.dart';
import '../data/bible_models.dart';

/// Écrire, modifier ou supprimer la note personnelle d'un verset.
Future<void> showNoteSheet(BuildContext context, VerseRef verse) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _NoteSheet(verse: verse),
);

class _NoteSheet extends ConsumerStatefulWidget {
  const _NoteSheet({required this.verse});

  final VerseRef verse;

  @override
  ConsumerState<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<_NoteSheet> {
  late final TextEditingController _text;
  late final bool _existing;

  @override
  void initState() {
    super.initState();
    final current = ref.read(notesProvider)[widget.verse];
    _existing = current != null;
    _text = TextEditingController(text: current ?? '');
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save(String? body) {
    ref.read(notesProvider.notifier).set(widget.verse, body);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final repo = ref.watch(bibleRepositoryProvider).value;
    final v = widget.verse;
    final title = repo == null
        ? ''
        : '${repo.book(v.bookId).name(Localizations.localeOf(context))} ${v.chapter}:${v.verse}';
    final verseText = repo?.verse(v)?.text ?? '';

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: inter(13, weight: FontWeight.w600, color: JColors.amber),
          ),
          const SizedBox(height: 6),
          Text(
            verseText,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: fraunces(16, weight: FontWeight.w400, height: 1.5),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            autofocus: true,
            minLines: 4,
            maxLines: 10,
            textCapitalization: TextCapitalization.sentences,
            style: inter(16, height: 1.5),
            decoration: InputDecoration(
              hintText: l10n.noteHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: JColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: JColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: JColors.amber),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (_existing)
                TextButton(
                  onPressed: () => _save(null),
                  style: TextButton.styleFrom(foregroundColor: JColors.textMuted, minimumSize: const Size(44, 52)),
                  child: Text(l10n.delete),
                ),
              const Spacer(),
              SizedBox(
                width: 180,
                child: FilledButton(onPressed: () => _save(_text.text), child: Text(l10n.save)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
