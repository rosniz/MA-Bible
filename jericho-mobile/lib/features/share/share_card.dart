import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../combats/presentation/wall_widget.dart';
import '../onboarding/onboarding_screens.dart' show JerichoMark;

enum ShareFormat {
  square(Size(360, 360)),
  story(Size(360, 640));

  const ShareFormat(this.size);

  /// Taille logique ; l'image est rendue à ×3 (1080 px de large).
  final Size size;
}

/// Ce qu'on partage : un verset, une déclaration ou une victoire.
class ShareContent {
  const ShareContent({required this.eyebrow, required this.body, this.reference, this.headline, this.wall});

  final String eyebrow;
  final String body;
  final String? reference;

  /// Grand titre (victoire : « 21 jours de combat »).
  final String? headline;

  /// Muraille tombée (victoire) : nombre de pierres.
  final ({int stones, int seed})? wall;

  String get caption => [
        ?headline,
        '« $body »',
        if (reference != null && reference!.isNotEmpty) reference!,
        '— Jéricho',
      ].join('\n');
}

/// La carte, au style de l'app : nuit, lueur d'aube, la marque Jéricho.
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.content, required this.format});

  final ShareContent content;
  final ShareFormat format;

  double get _bodySize {
    final story = format == ShareFormat.story;
    final n = content.body.length;
    final base = n < 70 ? 25.0 : n < 140 ? 21.0 : n < 240 ? 18.0 : 15.5;
    return story ? base + 3 : base;
  }

  @override
  Widget build(BuildContext context) {
    final story = format == ShareFormat.story;
    final size = format.size;
    final pad = story ? 34.0 : 28.0;
    return MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.noScaling),
      child: SizedBox.fromSize(
        size: size,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF050618), Color(0xFF0E0F1A), Color(0xFF1E1A34)],
              stops: [0, 0.55, 1],
            ),
          ),
          child: Stack(
            children: [
              // Lueur de l'aube en bas.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, 1.15),
                      radius: story ? 0.85 : 1.0,
                      colors: const [Color(0x66F2B544), Color(0x14F2B544), Color(0x00F2B544)],
                      stops: const [0, 0.55, 1],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(pad, pad, pad, pad * 0.8),
                child: Column(
                  children: [
                    JerichoMark(size: story ? 56 : 44),
                    const SizedBox(height: 10),
                    Text(content.eyebrow.toUpperCase(),
                        style: inter(10.5, weight: FontWeight.w700, letterSpacing: 2.2, color: JColors.amber)),
                    const Spacer(),
                    if (content.headline != null) ...[
                      Text(content.headline!, textAlign: TextAlign.center, style: fraunces(story ? 34 : 28, height: 1.1)),
                      SizedBox(height: story ? 18 : 12),
                    ],
                    Flexible(
                      flex: 8,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: size.width - pad * 2,
                          child: Text(
                            '« ${content.body} »',
                            textAlign: TextAlign.center,
                            style: fraunces(_bodySize, weight: FontWeight.w500, height: 1.42, color: JColors.text),
                          ),
                        ),
                      ),
                    ),
                    if (content.reference != null && content.reference!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(width: 28, height: 1.5, color: const Color(0x66F2B544)),
                      const SizedBox(height: 12),
                      Text(content.reference!,
                          textAlign: TextAlign.center,
                          style: inter(12.5, weight: FontWeight.w600, letterSpacing: 1.2, color: JColors.amber)),
                    ],
                    if (content.wall != null) ...[
                      SizedBox(height: story ? 28 : 14),
                      JerichoWall(
                        stones: content.wall!.stones,
                        fallen: content.wall!.stones,
                        seed: content.wall!.seed,
                        height: story ? 120 : 64,
                      ),
                    ],
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const JerichoMark(size: 18),
                        const SizedBox(width: 6),
                        Text('Jéricho', style: fraunces(13, color: const Color(0xCCF3EFE6))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Aperçu, choix du format, puis partage de l'image (WhatsApp, Instagram…).
Future<void> showShareSheet(BuildContext context, ShareContent content) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: JColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _ShareSheet(content: content),
    );

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.content});

  final ShareContent content;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final _key = GlobalKey();
  var _format = ShareFormat.square;
  var _busy = false;

  Future<void> _share() async {
    final l10n = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1080 / _format.size.width);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/jericho_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: widget.content.caption,
      ));
      if (mounted) Navigator.pop(context);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final maxPreview = MediaQuery.sizeOf(context).height * 0.52;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(color: JColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxPreview),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: ClipRRect(
                  key: ValueKey(_format),
                  borderRadius: BorderRadius.circular(18),
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _key,
                      child: ShareCard(content: widget.content, format: _format),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<ShareFormat>(
              segments: [
                ButtonSegment(value: ShareFormat.square, label: Text(l10n.shareSquare), icon: const Icon(Icons.crop_square_rounded)),
                ButtonSegment(value: ShareFormat.story, label: Text(l10n.shareStory), icon: const Icon(Icons.crop_portrait_rounded)),
              ],
              selected: {_format},
              onSelectionChanged: (s) => setState(() => _format = s.first),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _busy ? null : _share,
              icon: _busy
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.ios_share_rounded),
              label: Text(l10n.share),
            ),
          ],
        ),
      ),
    );
  }
}
