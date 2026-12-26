import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/widgets/dawn_scene.dart';
import '../../l10n/app_localizations.dart';

/// « Soutenir Jéricho » : l'application est gratuite, les dons passent par Mobile Money.
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Bleed(
            by: 20,
            child: DawnPageHeader(title: l10n.supportTitle, subtitle: l10n.supportSubtitle),
          ),
          Text(l10n.supportBody, style: inter(15, height: 1.6)),
          const SizedBox(height: 20),
          _MoneyCard(
            operator: 'Orange Money',
            color: const Color(0xFFFF7900),
            number: orangeMoneyNumber,
            menu: '#150#',
          ),
          const SizedBox(height: 12),
          _MoneyCard(
            operator: 'MTN Mobile Money',
            color: const Color(0xFFFFCC00),
            number: mtnMoMoNumber,
            menu: '*126#',
          ),
          const SizedBox(height: 20),
          Text(l10n.supportHowTo, style: inter(13, color: JColors.textMuted, height: 1.5)),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(Icons.favorite_rounded, color: JColors.amber, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.supportThanks, style: fraunces(17, height: 1.4))),
            ],
          ),
        ],
      ),
    );
  }
}

/// 695538075 → 6 95 53 80 75
String formatCameroonNumber(String n) =>
    n.length == 9 ? '${n[0]} ${n.substring(1, 3)} ${n.substring(3, 5)} ${n.substring(5, 7)} ${n.substring(7)}' : n;

class _MoneyCard extends StatelessWidget {
  const _MoneyCard({required this.operator, required this.color, required this.number, required this.menu});

  final String operator;
  final Color color;
  final String number;

  /// Code du menu de l'opérateur, ouvert dans le composeur (rien n'est envoyé tout seul).
  final String menu;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: JColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(operator, style: inter(15, weight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SelectableText(formatCameroonNumber(number), style: fraunces(26, weight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(donationName, style: inter(14, color: JColors.textMuted)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: number));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.supportNumberCopied)));
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(l10n.supportCopy),
              ),
              TextButton.icon(
                onPressed: () => launchUrl(Uri.parse('tel:${Uri.encodeComponent(menu)}')),
                icon: const Icon(Icons.dialpad_rounded, size: 18),
                label: Text(l10n.supportOpenMenu(menu)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
