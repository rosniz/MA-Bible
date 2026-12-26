import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../audio/speak.dart';
import '../theme.dart';

/// « Écouter » : la voix du téléphone lit [text], avec la musique de fond.
/// Pendant la lecture, le bouton devient « Arrêter la lecture ».
class SpeakButton extends ConsumerWidget {
  const SpeakButton({super.key, required this.id, required this.text});

  /// Identifie ce qui est lu (un seul texte lu à la fois dans l'application).
  final String id;
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final reading = ref.watch(speakProvider) == id;
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: JColors.amber,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      onPressed: () async {
        final speak = ref.read(speakProvider.notifier);
        if (reading) return speak.stop(id);
        final messenger = ScaffoldMessenger.of(context);
        if (await speak.speak(id, text) == SpeakStart.noVoice) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.noTtsVoice)));
        }
      },
      icon: Icon(reading ? Icons.stop_rounded : Icons.volume_up_rounded, size: 20),
      label: Text(reading ? l10n.stopReading : l10n.listen, style: inter(13, weight: FontWeight.w600)),
    );
  }
}

/// Arrête la voix quand on quitte l'écran qui l'a lancée.
class SpeakScope extends ConsumerStatefulWidget {
  const SpeakScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SpeakScope> createState() => _SpeakScopeState();
}

class _SpeakScopeState extends ConsumerState<SpeakScope> {
  late final Speak _speak;

  @override
  void initState() {
    super.initState();
    _speak = ref.read(speakProvider.notifier);
  }

  @override
  void dispose() {
    _speak.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
