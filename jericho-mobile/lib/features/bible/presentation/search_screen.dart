import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../bible_providers.dart';

class BibleSearchScreen extends ConsumerStatefulWidget {
  const BibleSearchScreen({super.key});

  @override
  ConsumerState<BibleSearchScreen> createState() => _BibleSearchScreenState();
}

class _BibleSearchScreenState extends ConsumerState<BibleSearchScreen> {
  String _query = '';
  Timer? _debounce;

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => setState(() => _query = value.trim()));
  }

  @override
  void dispose() {
    _debounce?.cancel();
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
          child: TextField(
            autofocus: true,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            style: inter(16),
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search_rounded, color: JColors.textMuted),
            ),
          ),
        ),
      ),
      body: _query.length < 2 || repo == null
          ? const SizedBox.shrink()
          : ref.watch(searchResultsProvider(_query)).when(
                loading: () => const SizedBox.shrink(),
                error: (e, _) => Center(child: Text(l10n.errorGeneric)),
                data: (results) => results.isEmpty
                    ? Center(child: Text(l10n.searchEmpty, style: inter(15, color: JColors.textMuted)))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        itemCount: results.length + 1,
                        separatorBuilder: (_, i) => i == 0 ? const SizedBox(height: 4) : const Divider(height: 24),
                        itemBuilder: (context, i) {
                          if (i == 0) {
                            return Text(l10n.searchResults(results.length), style: inter(13, color: JColors.textMuted));
                          }
                          final v = results[i - 1];
                          final ref0 = '${repo.book(v.bookId).name(locale)} ${v.chapter}:${v.number}';
                          return InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              ref.read(readerPositionProvider.notifier).open(v.bookId, v.chapter);
                              context.pop();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(ref0, style: inter(13, weight: FontWeight.w600, color: JColors.amber)),
                                  const SizedBox(height: 4),
                                  Text(v.text, style: fraunces(17, weight: FontWeight.w400, height: 1.5)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
    );
  }
}
