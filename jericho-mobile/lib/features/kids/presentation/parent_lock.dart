import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../kids_data.dart';

/// Demande le code parent. Renvoie vrai si le code est bon (ou si le mode enfant est éteint).
Future<bool> askParentPin(BuildContext context, WidgetRef ref) async {
  if (!ref.read(kidsModeProvider)) return true;
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => const _PinDialog(mode: _PinMode.check),
  );
  return ok ?? false;
}

/// Active le mode enfant : explication, puis choix du code parent (saisi deux fois).
Future<bool> enableKidsMode(BuildContext context, WidgetRef ref) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => const _PinDialog(mode: _PinMode.create),
  );
  return ok ?? false;
}

enum _PinMode { create, check }

class _PinDialog extends ConsumerStatefulWidget {
  const _PinDialog({required this.mode});

  final _PinMode mode;

  @override
  ConsumerState<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends ConsumerState<_PinDialog> {
  // Après 5 erreurs, 30 secondes d'attente (gardé tant que l'application tourne).
  static int _fails = 0;
  static DateTime? _lockedUntil;

  final _pin = TextEditingController();
  String? _first;
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = L10n.of(context);
    final pin = _pin.text;
    if (pin.length != 4) return;
    final kids = ref.read(kidsModeProvider.notifier);
    if (widget.mode == _PinMode.check) {
      final locked = _lockedUntil;
      if (locked != null && DateTime.now().isBefore(locked)) {
        setState(() => _error = l10n.parentPinWait(locked.difference(DateTime.now()).inSeconds + 1));
        _pin.clear();
        return;
      }
      if (kids.checkPin(pin)) {
        _fails = 0;
        _lockedUntil = null;
        Navigator.pop(context, true);
      } else {
        HapticFeedback.heavyImpact();
        _fails++;
        if (_fails >= 5) {
          _fails = 0;
          _lockedUntil = DateTime.now().add(const Duration(seconds: 30));
        }
        setState(() => _error = _lockedUntil != null ? l10n.parentPinWait(30) : l10n.parentPinWrong);
        _pin.clear();
      }
      return;
    }
    if (_first == null) {
      setState(() {
        _first = pin;
        _error = null;
      });
      _pin.clear();
    } else if (_first == pin) {
      kids.enable(pin);
      Navigator.pop(context, true);
    } else {
      setState(() {
        _first = null;
        _error = l10n.parentPinMismatch;
      });
      _pin.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final create = widget.mode == _PinMode.create;
    final title = create ? l10n.kidsModeTitle : l10n.parentPinTitle;
    final body = !create ? l10n.parentPinBody : (_first == null ? l10n.kidsModeIntro : l10n.parentPinConfirm);
    return AlertDialog(
      scrollable: true,
      title: Text(title, style: fraunces(22)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(body, style: inter(14, color: JColors.textMuted, height: 1.45)),
          const SizedBox(height: 16),
          TextField(
            controller: _pin,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: inter(28, weight: FontWeight.w700).copyWith(letterSpacing: 18),
            decoration: InputDecoration(
              counterText: '',
              hintText: '••••',
              labelText: create && _first == null ? l10n.parentPinNew : l10n.parentPinLabel,
              errorText: _error,
              errorMaxLines: 3,
            ),
            onChanged: (v) {
              setState(() {});
              if (v.length == 4) _submit();
            },
          ),
          if (!create) ...[
            const SizedBox(height: 8),
            Text(l10n.parentPinForgot, style: inter(12.5, color: JColors.textMuted, height: 1.4)),
          ],
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(onPressed: _pin.text.length == 4 ? _submit : null, child: Text(l10n.validate)),
            ),
          ],
        ),
      ],
    );
  }
}
