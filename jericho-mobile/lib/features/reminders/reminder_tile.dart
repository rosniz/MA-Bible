import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import 'reminder_plan.dart';
import 'reminders.dart';

/// Interrupteur du rappel quotidien, avec choix de l'heure.
class ReminderTile extends ConsumerWidget {
  const ReminderTile({
    super.key,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    this.leading,
    this.titleStyle,
  });

  final EdgeInsetsGeometry contentPadding;

  /// Remplace l'icône de cloche par défaut.
  final Widget? leading;

  final TextStyle? titleStyle;

  static const _defaultTime = (hour: 6, minute: 0);

  Future<void> _set(BuildContext context, WidgetRef ref, ReminderTime? time) async {
    final l10n = L10n.of(context);
    final ok = await ref.read(reminderTimeProvider.notifier).set(time);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.reminderDenied)));
    }
  }

  Future<void> _pick(BuildContext context, WidgetRef ref, ReminderTime current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked != null && context.mounted) await _set(context, ref, (hour: picked.hour, minute: picked.minute));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final time = ref.watch(reminderTimeProvider);
    final label = time == null
        ? l10n.reminderOff
        : l10n.reminderAt(
            MaterialLocalizations.of(context).formatTimeOfDay(
              TimeOfDay(hour: time.hour, minute: time.minute),
              alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
            ),
          );

    return ListTile(
      contentPadding: contentPadding,
      leading: leading ?? const Icon(Icons.notifications_none_rounded, color: JColors.amber),
      title: Text(l10n.reminderTitle, style: titleStyle ?? inter(16, weight: FontWeight.w500)),
      subtitle: Text(label, style: inter(13, color: time == null ? JColors.textMuted : JColors.amber)),
      onTap: () => _pick(context, ref, time ?? _defaultTime),
      trailing: Switch(
        value: time != null,
        onChanged: (on) => on ? _pick(context, ref, _defaultTime) : _set(context, ref, null),
      ),
    );
  }
}
