import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';

/// Micro de dictée : appuyer pour parler, le texte reconnu remplit le champ.
/// La reconnaissance est celle d'Android, dans la langue de l'app.
class MicButton extends StatefulWidget {
  const MicButton({super.key, required this.controller, this.onListening});

  final TextEditingController controller;
  final ValueChanged<bool>? onListening;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton> with SingleTickerProviderStateMixin {
  static final _speech = SpeechToText();
  static bool? _available;

  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _listening = false;
  String _before = '';

  @override
  void dispose() {
    if (_listening) _speech.stop();
    _pulse.dispose();
    super.dispose();
  }

  void _setListening(bool value) {
    if (!mounted || value == _listening) return;
    setState(() => _listening = value);
    value ? _pulse.repeat(reverse: true) : _pulse.stop();
    widget.onListening?.call(value);
  }

  Future<void> _toggle() async {
    final l10n = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (_listening) {
      await _speech.stop();
      _setListening(false);
      return;
    }
    try {
      _available ??= await _speech.initialize(
        options: [SpeechToText.androidNoBluetooth],
        onStatus: (s) {
          if (s == SpeechToText.doneStatus || s == SpeechToText.notListeningStatus) _setListening(false);
        },
        onError: (_) => _setListening(false),
      );
    } on PlatformException {
      _available = false;
    }
    if (!(_available ?? false)) {
      // Refus du micro, ou pas de service de reconnaissance sur le téléphone.
      final denied = !(await _speech.hasPermission);
      _available = null; // on réessaiera au prochain appui
      messenger.showSnackBar(SnackBar(content: Text(denied ? l10n.micDenied : l10n.micUnavailable)));
      return;
    }
    if (!mounted) return;
    final lang = Localizations.localeOf(context).languageCode;
    _before = widget.controller.text.trim();
    HapticFeedback.selectionClick();
    _setListening(true);
    await _speech.listen(
      onResult: (r) {
        final text = [if (_before.isNotEmpty) _before, r.recognizedWords].join(' ');
        widget.controller.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
        if (r.finalResult) _setListening(false);
      },
      listenOptions: SpeechListenOptions(
        localeId: lang == 'en' ? 'en_US' : 'fr_FR',
        partialResults: true,
        listenMode: ListenMode.dictation,
        pauseFor: const Duration(seconds: 4),
        listenFor: const Duration(minutes: 2),
        autoPunctuation: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Tooltip(
      message: _listening ? l10n.listening : l10n.messageHint,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) => Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: _listening
                ? [
                    BoxShadow(
                      color: JColors.amber.withValues(alpha: 0.25 + 0.25 * _pulse.value),
                      blurRadius: 8 + 10 * _pulse.value,
                    ),
                  ]
                : null,
          ),
          child: child,
        ),
        child: IconButton.filled(
          onPressed: _toggle,
          style: IconButton.styleFrom(
            backgroundColor: _listening ? JColors.amber : JColors.surfaceHigh,
            foregroundColor: _listening ? JColors.onAmber : JColors.text,
          ),
          icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_none_rounded),
        ),
      ),
    );
  }
}
