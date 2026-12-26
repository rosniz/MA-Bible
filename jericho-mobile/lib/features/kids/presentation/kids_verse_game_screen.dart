import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../kids_data.dart';

const _danger = Color(0xFFE5737A);

/// Mot à cacher pour la 2e étape : le plus long (sans la ponctuation).
int hiddenWordIndex(List<String> words) {
  var best = 0;
  for (var i = 1; i < words.length; i++) {
    if (cleanWord(words[i]).length > cleanWord(words[best]).length) best = i;
  }
  return best;
}

String cleanWord(String w) => w.replaceAll(RegExp(r"[^\p{L}\p{N}'’-]", unicode: true), '');

/// Jeu du verset : 1) remettre les mots dans l'ordre, 2) retrouver le mot qui manque.
class KidsVerseGameScreen extends ConsumerStatefulWidget {
  const KidsVerseGameScreen({super.key, required this.storyId});

  final String storyId;

  @override
  ConsumerState<KidsVerseGameScreen> createState() => _KidsVerseGameScreenState();
}

enum _Step { order, missing, done }

class _KidsVerseGameScreenState extends ConsumerState<KidsVerseGameScreen> {
  final _rnd = Random();
  _Step _step = _Step.order;

  List<String> _words = const [];
  // Étape 1 : indices des mots dans la réserve (mélangés) et dans la réponse.
  List<int> _pool = [];
  final List<int> _answer = [];
  int? _shaking;

  // Étape 2.
  int _hidden = 0;
  List<String> _options = const [];
  String? _missed;
  int _won = 0;

  void _setup(KidsStory story, List<KidsStory> all) {
    if (_words.isNotEmpty) return;
    _words = story.memoryExcerpt.split(RegExp(r'\s+'));
    _pool = List.generate(_words.length, (i) => i);
    do {
      _pool.shuffle(_rnd);
    } while (_words.length > 2 && _isSorted(_pool));
    _hidden = hiddenWordIndex(_words);
    final answer = cleanWord(_words[_hidden]);
    final others = {
      for (final s in all)
        if (s.id != story.id)
          // Sans le premier mot de chaque verset : sa majuscule trahirait l'intrus.
          for (final w in s.memoryExcerpt.split(RegExp(r'\s+')).skip(1))
            if (cleanWord(w).length >= 4 && cleanWord(w).toLowerCase() != answer.toLowerCase()) cleanWord(w),
    }.toList()..shuffle(_rnd);
    _options = [answer, ...others.take(2)]..shuffle(_rnd);
  }

  static bool _isSorted(List<int> l) {
    for (var i = 0; i < l.length; i++) {
      if (l[i] != i) return false;
    }
    return true;
  }

  /// Mot touché : s'il est le bon, il rejoint la phrase ; sinon il clignote en rouge et reste.
  void _pick(int index) {
    // Deux mots identiques sont interchangeables : on compare les textes.
    if (_words[index] != _words[_answer.length]) {
      HapticFeedback.heavyImpact();
      setState(() => _shaking = index);
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted && _shaking == index) setState(() => _shaking = null);
      });
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _shaking = null;
      _pool.remove(index);
      _answer.add(index);
    });
    if (_pool.isEmpty) {
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => _step = _Step.missing);
      });
    }
  }

  void _choose(String option) {
    if (option.toLowerCase() == cleanWord(_words[_hidden]).toLowerCase()) {
      HapticFeedback.mediumImpact();
      setState(() {
        _won = ref.read(kidsRewardsProvider.notifier).verseLearned(widget.storyId);
        _step = _Step.done;
      });
    } else {
      HapticFeedback.heavyImpact();
      setState(() => _missed = option);
    }
  }

  void _restart() => setState(() {
    _words = const [];
    _answer.clear();
    _missed = null;
    _step = _Step.order;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final storyAsync = ref.watch(kidsStoryProvider(widget.storyId));
    final all = ref.watch(kidsStoriesProvider).value ?? const <KidsStory>[];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.kidsVerseGame)),
      body: storyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (story) {
          if (story == null || all.isEmpty) return const Center(child: CircularProgressIndicator());
          _setup(story, all);
          final memoryRef = ref.watch(kidsMemoryRefProvider(story.memory)).value ?? '';
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _Steps(step: _step.index, colors: story.colors),
                const SizedBox(height: 20),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (_step) {
                    _Step.order => _buildOrder(l10n, story, memoryRef),
                    _Step.missing => _buildMissing(l10n, story, memoryRef),
                    _Step.done => _buildDone(l10n, story, memoryRef),
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrder(L10n l10n, KidsStory story, String memoryRef) {
    final solved = _pool.isEmpty && _answer.isNotEmpty;
    final accent = story.colors.last;
    return Column(
      key: const ValueKey('order'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.kidsOrderTitle, style: fraunces(22)),
        const SizedBox(height: 4),
        Text(l10n.kidsOrderHint, style: inter(14, color: JColors.textMuted)),
        const SizedBox(height: 16),
        // La réponse en construction.
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 120),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: solved ? accent.withValues(alpha: 0.16) : JColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: solved ? accent : JColors.border, width: 1.5),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final i in _answer) _WordChip(word: _words[i], filled: true, color: accent)],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          memoryRef,
          textAlign: TextAlign.end,
          style: inter(13, color: JColors.textMuted),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final i in _pool)
              _WordChip(
                word: _words[i],
                filled: _shaking == i,
                color: _shaking == i ? _danger : accent,
                onTap: () => _pick(i),
              ),
          ],
        ),
        if (_shaking != null) ...[
          const SizedBox(height: 16),
          Text(
            l10n.kidsNotThisOne,
            textAlign: TextAlign.center,
            style: inter(15, weight: FontWeight.w600),
          ),
        ],
      ],
    );
  }

  Widget _buildMissing(L10n l10n, KidsStory story, String memoryRef) {
    final accent = story.colors.last;
    return Column(
      key: const ValueKey('missing'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.kidsMissingTitle, style: fraunces(22)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: JColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: JColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  style: fraunces(21, height: 1.5),
                  children: [
                    for (var i = 0; i < _words.length; i++) ...[
                      if (i == _hidden)
                        TextSpan(
                          text: _words[i].replaceAll(cleanWord(_words[i]), '_' * 6),
                          style: TextStyle(color: accent, fontWeight: FontWeight.w700),
                        )
                      else
                        TextSpan(text: _words[i]),
                      if (i < _words.length - 1) const TextSpan(text: ' '),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(memoryRef, style: inter(13, color: JColors.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        for (final o in _options) ...[
          SizedBox(
            height: 56,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: o == _missed ? _danger : accent, width: 1.5),
                foregroundColor: o == _missed ? _danger : JColors.text,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: o == _missed ? null : () => _choose(o),
              child: Text(o, style: inter(18, weight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (_missed != null)
          Text(
            l10n.kidsTryAgain,
            textAlign: TextAlign.center,
            style: inter(15, weight: FontWeight.w600),
          ),
      ],
    );
  }

  Widget _buildDone(L10n l10n, KidsStory story, String memoryRef) {
    return Column(
      key: const ValueKey('done'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.4, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (context, v, child) => Transform.scale(scale: v, child: child),
          child: const Icon(Icons.stars_rounded, size: 110, color: JColors.amber),
        ),
        const SizedBox(height: 12),
        Text(l10n.kidsBravo, textAlign: TextAlign.center, style: fraunces(30)),
        const SizedBox(height: 6),
        Text(
          _won > 0 ? l10n.kidsStarsWon(_won) : l10n.kidsAlreadyToday,
          textAlign: TextAlign.center,
          style: inter(16, color: JColors.textMuted),
        ),
        const SizedBox(height: 22),
        KidsVerseQuote(text: story.memoryExcerpt, reference: memoryRef, colors: story.colors),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.check_rounded),
          label: Text(l10n.kidsFinish),
        ),
        const SizedBox(height: 8),
        TextButton.icon(onPressed: _restart, icon: const Icon(Icons.replay_rounded), label: Text(l10n.kidsPlayAgain)),
      ],
    );
  }
}

/// Le verset en grand, sur le dégradé de l'histoire.
class KidsVerseQuote extends StatelessWidget {
  const KidsVerseQuote({super.key, required this.text, required this.reference, required this.colors});

  final String text;
  final String reference;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('«\u00A0$text\u00A0»', style: fraunces(21, color: Colors.white, height: 1.4)),
          const SizedBox(height: 10),
          Text(
            reference,
            style: inter(14, weight: FontWeight.w600, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.step, required this.colors});

  final int step;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 8,
              decoration: BoxDecoration(
                color: i <= step ? colors.last : JColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          if (i < 2) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.word, required this.color, this.filled = false, this.onTap});

  final String word;
  final Color color;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? color : JColors.surface,
      shape: StadiumBorder(side: BorderSide(color: color, width: 1.5)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Text(
            word,
            style: inter(17, weight: FontWeight.w600, color: filled ? Colors.white : JColors.text),
          ),
        ),
      ),
    );
  }
}
