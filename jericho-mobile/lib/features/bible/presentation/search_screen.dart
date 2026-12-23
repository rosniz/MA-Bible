import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../bible_providers.dart';
import '../data/bible_models.dart';

enum _Scope { all, oldTestament, newTestament }

class BibleSearchScreen extends ConsumerStatefulWidget {
  const BibleSearchScreen({super.key});

  @override
  ConsumerState<BibleSearchScreen> createState() => _BibleSearchScreenState();
}

class _BibleSearchScreenState extends ConsumerState<BibleSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  _Scope _scope = _Scope.all;
  Timer? _debounce;

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => setState(() => _query = value.trim()));
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _query = '');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final repo = ref.watch(bibleRepositoryProvider).value;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => TextField(
              controller: _controller,
              autofocus: true,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              style: inter(16),
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded, color: JColors.textMuted),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                        icon: const Icon(Icons.cancel_rounded, color: JColors.textMuted, size: 20),
                        onPressed: _clear,
                      ),
              ),
            ),
          ),
        ),
      ),
      body: _query.length < 2 || repo == null
          ? const SizedBox.shrink()
          : ref
                .watch(searchResultsProvider(_query))
                .when(
                  loading: () => const SizedBox.shrink(),
                  error: (e, _) => Center(child: Text(l10n.errorGeneric)),
                  data: (all) {
                    if (all.isEmpty) {
                      return Center(
                        child: Text(l10n.searchEmpty, style: inter(15, color: JColors.textMuted)),
                      );
                    }
                    bool isNt(Verse v) => repo.book(v.bookId).isNewTestament;
                    final counts = {
                      _Scope.all: all.length,
                      _Scope.oldTestament: all.where((v) => !isNt(v)).length,
                      _Scope.newTestament: all.where(isNt).length,
                    };
                    final results = switch (_scope) {
                      _Scope.all => all,
                      _Scope.oldTestament => all.where((v) => !isNt(v)).toList(),
                      _Scope.newTestament => all.where(isNt).toList(),
                    };
                    final terms = searchTerms(_query);

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                      itemCount: results.length + 2,
                      separatorBuilder: (_, i) => SizedBox(height: i < 2 ? 12 : 10),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final (scope, label) in [
                                (_Scope.all, l10n.searchAll),
                                (_Scope.oldTestament, l10n.oldTestament),
                                (_Scope.newTestament, l10n.newTestament),
                              ])
                                _ScopeChip(
                                  label: '$label · ${counts[scope]}',
                                  selected: _scope == scope,
                                  onTap: counts[scope] == 0 ? null : () => setState(() => _scope = scope),
                                ),
                            ],
                          );
                        }
                        if (i == 1) {
                          return Text(l10n.searchResults(results.length), style: inter(13, color: JColors.textMuted));
                        }
                        final v = results[i - 2];
                        return _ResultCard(
                          reference: '${repo.book(v.bookId).name(locale)} ${v.chapter}:${v.number}',
                          badge: isNt(v) ? l10n.newTestamentShort : l10n.oldTestamentShort,
                          text: v.text,
                          terms: terms,
                          onTap: () {
                            ref.read(readerPositionProvider.notifier).open(v.bookId, v.chapter);
                            context.go('/bible/read');
                          },
                        );
                      },
                    );
                  },
                ),
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? JColors.amber : Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: selected ? JColors.amber : JColors.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: inter(
              13,
              weight: FontWeight.w600,
              color: selected
                  ? JColors.onAmber
                  : onTap == null
                  ? JColors.textMuted.withValues(alpha: 0.5)
                  : JColors.text,
            ),
          ),
        ),
      ),
    ),
  );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.reference,
    required this.badge,
    required this.text,
    required this.terms,
    required this.onTap,
  });

  final String reference;
  final String badge;
  final String text;
  final List<String> terms;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final base = fraunces(17, weight: FontWeight.w400, height: 1.5);
    return Material(
      color: JColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: JColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.menu_book_outlined, size: 20, color: JColors.amber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(reference, style: fraunces(18, weight: FontWeight.w600)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: JColors.amberBorder),
                      color: JColors.amberSurface,
                    ),
                    child: Text(
                      badge,
                      style: inter(11, weight: FontWeight.w700, color: JColors.amber),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    for (final (part, hit) in highlightParts(text, terms))
                      TextSpan(
                        text: part,
                        style: hit
                            ? base.copyWith(
                                color: JColors.onAmber,
                                backgroundColor: JColors.amber,
                                fontWeight: FontWeight.w600,
                              )
                            : null,
                      ),
                  ],
                ),
                style: base,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mots de la recherche, sans accents et en minuscules.
List<String> searchTerms(String query) => RegExp(
  r'[\p{L}\p{N}]+',
  unicode: true,
).allMatches(query).map((m) => foldAccents(m.group(0)!)).toList(growable: false);

const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a', //
  'ç': 'c', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'î': 'i', 'ï': 'i', 'í': 'i', 'ì': 'i', //
  'ô': 'o', 'ö': 'o', 'ó': 'o', 'ò': 'o', 'õ': 'o', //
  'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u', //
  'ÿ': 'y', 'ñ': 'n',
};

/// Minuscules sans accents, un caractère pour un caractère (les positions
/// restent alignées avec le texte d'origine).
String foldAccents(String s) {
  final lower = s.toLowerCase();
  if (lower.length != s.length) return s; // cas exotique : on ne touche à rien
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    out.write(_accents[ch] ?? ch);
  }
  return out.toString();
}

/// Découpe [text] en morceaux, en marquant les mots qui commencent par l'un
/// des [terms] (comme la recherche : « mura » marque « murailles »).
List<(String, bool)> highlightParts(String text, List<String> terms) {
  if (terms.isEmpty) return [(text, false)];
  final folded = foldAccents(text);
  if (folded.length != text.length) return [(text, false)];
  final parts = <(String, bool)>[];
  var last = 0;
  for (final m in RegExp(r'[\p{L}\p{N}]+', unicode: true).allMatches(folded)) {
    final word = m.group(0)!;
    if (!terms.any(word.startsWith)) continue;
    if (m.start > last) parts.add((text.substring(last, m.start), false));
    parts.add((text.substring(m.start, m.end), true));
    last = m.end;
  }
  if (last < text.length) parts.add((text.substring(last), false));
  return parts;
}
