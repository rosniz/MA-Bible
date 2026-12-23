import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Le décor de Jéricho : le soleil se lève derrière une muraille en ruine.
///
/// Dessiné en code (net à toutes les tailles, aucun poids d'image). Les
/// paramètres permettent de varier la scène d'un écran à l'autre :
/// - [sunX] : position horizontale du soleil (0 = gauche, 1 = droite) ;
/// - [horizon] : hauteur du pied de la muraille (fraction de la hauteur) ;
/// - [ruin] : 0 = muraille encore haute, 1 = muraille tombée (victoire) ;
/// - [seed] : forme des créneaux et des gravats.
class DawnScene extends StatelessWidget {
  const DawnScene({
    super.key,
    this.sunX = 0.55,
    this.horizon = 0.78,
    this.ruin = 0.3,
    this.sunSize = 1,
    this.seed = 1,
    this.fade = DawnFade.none,
  });

  final double sunX;
  final double horizon;
  final double ruin;
  final double sunSize;
  final int seed;
  final DawnFade fade;

  @override
  Widget build(BuildContext context) {
    Widget scene = RepaintBoundary(
      child: CustomPaint(
        painter: _DawnPainter(sunX: sunX, horizon: horizon, ruin: ruin, sunSize: sunSize, seed: seed),
        size: Size.infinite,
      ),
    );
    return ExcludeSemantics(child: fade.apply(scene));
  }
}

/// Les illustrations de l'app. Chacune a une image peinte facultative dans
/// assets/illustrations/ ; tant qu'elle manque, la scène dessinée la remplace.
enum DawnArt {
  /// En-tête d'écran : muraille et soleil à droite, place pour le titre à gauche.
  header('dawn_header', DawnFade.left, Alignment.centerRight),

  /// Coin d'une carte mise en avant (verset, citation).
  card('dawn_card', DawnFade.corner, Alignment.bottomRight),

  /// Grande scène centrée (prière).
  panorama('dawn_panorama', DawnFade.bottom, Alignment.center),

  /// Muraille tombée (victoire).
  victory('dawn_victory', DawnFade.bottom, Alignment(0, 0.3)),

  /// Collines à l'aube, en bas des écrans d'accueil.
  horizon('dawn_horizon', DawnFade.top, Alignment.bottomCenter);

  const DawnArt(this.file, this.fade, this.alignment);

  final String file;
  final DawnFade fade;
  final Alignment alignment;

  String get asset => 'assets/illustrations/$file.webp';

  DawnScene get fallback => switch (this) {
    header => const DawnScene(seed: 1, sunX: 0.62, horizon: 0.8, fade: DawnFade.left),
    card => const DawnScene(seed: 2, sunX: 0.7, horizon: 0.86, sunSize: 0.9, fade: DawnFade.corner),
    panorama => const DawnScene(seed: 5, sunX: 0.5, horizon: 0.78, sunSize: 1.3, ruin: 0.25, fade: DawnFade.bottom),
    victory => const DawnScene(seed: 3, sunX: 0.5, horizon: 0.74, sunSize: 1.4, ruin: 1, fade: DawnFade.bottom),
    horizon => const DawnScene(seed: 9, sunX: 0.5, horizon: 0.92, sunSize: 0.7, ruin: 1, fade: DawnFade.top),
  };
}

/// Affiche une [DawnArt] : l'image peinte si elle est livrée, sinon la scène dessinée.
class DawnIllustration extends StatelessWidget {
  const DawnIllustration(this.art, {super.key});

  final DawnArt art;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      art.asset,
      fit: BoxFit.cover,
      alignment: art.alignment,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, sync) =>
          frame == null && !sync ? const SizedBox.expand() : art.fade.apply(child),
      errorBuilder: (context, error, stack) => art.fallback,
    ),
  );
}

/// Bords de la scène qui se fondent dans le fond de l'écran.
enum DawnFade {
  none,

  /// Fondu à gauche et en bas : scène posée à droite d'un en-tête.
  left,

  /// Fondu en bas seulement : grande scène pleine largeur.
  bottom,

  /// Fondu à gauche et en haut : coin bas-droit d'une carte.
  corner,

  /// Fondu en haut : bandeau au pied d'un écran.
  top;

  Widget apply(Widget child) {
    var out = child;
    for (final gradient in gradients) {
      out = ShaderMask(blendMode: BlendMode.dstIn, shaderCallback: gradient.createShader, child: out);
    }
    return out;
  }

  List<LinearGradient> get gradients => switch (this) {
    none => const [],
    left => const [
      LinearGradient(colors: [Colors.transparent, Colors.white], stops: [0.05, 0.55]),
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
        stops: [0, 0.15, 0.65, 1],
      ),
    ],
    bottom => const [
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
        stops: [0, 0.18, 0.82, 1],
      ),
    ],
    top => const [
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.white],
        stops: [0, 0.6],
      ),
    ],
    corner => const [
      LinearGradient(colors: [Colors.transparent, Colors.white], stops: [0, 0.5]),
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.white],
        stops: [0, 0.4],
      ),
    ],
  };
}

class _DawnPainter extends CustomPainter {
  _DawnPainter({
    required this.sunX,
    required this.horizon,
    required this.ruin,
    required this.sunSize,
    required this.seed,
  });

  final double sunX;
  final double horizon;
  final double ruin;
  final double sunSize;
  final int seed;

  static const _sunCore = Color(0xFFFFE7A3);
  static const _sunMid = Color(0xFFFFC041);
  static const _sunEdge = Color(0xFFF2922B);
  static const _stoneTop = Color(0xFF5A5478);
  static const _stoneBottom = Color(0xFF2C2943);
  static const _hill = Color(0xFF17152A);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;
    final base = h * horizon;
    final brickH = (h * 0.085).clamp(7.0, 22.0);
    final brickW = brickH * 1.95;
    final gap = math.max(1.5, brickH * 0.12);
    final sun = Offset(w * sunX, base - brickH * 2.0);
    final sunR = brickH * 2.7 * sunSize;

    _sky(canvas, size, sun, sunR, base);
    _sunDisk(canvas, sun, sunR);
    _hills(canvas, size, sun, base, brickH);
    _lightPath(canvas, size, sun, base);
    _walls(canvas, size, sun, base, brickW, brickH, gap);
    _rubble(canvas, size, sun, base, brickH);
  }

  void _sky(Canvas canvas, Size size, Offset sun, double sunR, double base) {
    // Halo large et aplati, puis lueur chaude près de l'horizon.
    canvas.save();
    canvas.translate(sun.dx, sun.dy);
    canvas.scale(2.4, 1);
    final haloR = sunR * 4.2;
    canvas.drawCircle(
      Offset.zero,
      haloR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _sunMid.withValues(alpha: 0.55),
            _sunEdge.withValues(alpha: 0.22),
            const Color(0xFF7A3A5A).withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0, 0.3, 0.65, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: haloR)),
    );
    canvas.restore();
    canvas.drawCircle(
      sun,
      sunR * 2,
      Paint()
        ..shader = RadialGradient(colors: [_sunCore.withValues(alpha: 0.6), Colors.transparent])
            .createShader(Rect.fromCircle(center: sun, radius: sunR * 2)),
    );
  }

  void _sunDisk(Canvas canvas, Offset sun, double sunR) {
    canvas.drawCircle(
      sun,
      sunR,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.3),
          colors: [_sunCore, _sunMid, _sunEdge],
          stops: [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: sun, radius: sunR)),
    );
  }

  void _hills(Canvas canvas, Size size, Offset sun, double base, double brickH) {
    final rnd = math.Random(seed * 31 + 5);
    final phase = rnd.nextDouble() * math.pi * 2;
    final top = base - brickH * 1.3;
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width; x += 4) {
      final y =
          top +
          math.sin(x / size.width * math.pi * 2.2 + phase) * brickH * 0.55 +
          math.sin(x / size.width * math.pi * 5.3 + phase * 2) * brickH * 0.2;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF241F38), _hill, JColors.background.withValues(alpha: 0.0)],
          stops: const [0, 0.5, 1],
        ).createShader(Rect.fromLTRB(0, top - brickH, size.width, size.height)),
    );
    // Liseré de lumière sur la crête, plus vif près du soleil.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = RadialGradient(colors: [_sunMid.withValues(alpha: 0.7), Colors.transparent])
            .createShader(Rect.fromCircle(center: sun, radius: size.width * 0.45)),
    );
  }

  void _lightPath(Canvas canvas, Size size, Offset sun, double base) {
    final path = Path()
      ..moveTo(sun.dx - size.width * 0.04, base)
      ..lineTo(sun.dx + size.width * 0.04, base)
      ..lineTo(sun.dx + size.width * 0.3, size.height)
      ..lineTo(sun.dx - size.width * 0.3, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_sunMid.withValues(alpha: 0.28), Colors.transparent],
        ).createShader(Rect.fromLTRB(0, base, size.width, size.height)),
    );
  }

  /// Hauteur de la muraille (en rangées) à l'abscisse [x] : une brèche autour
  /// du soleil, des créneaux irréguliers ailleurs.
  int _rowsAt(double x, Size size, Offset sun, int maxRows, List<double> noise, double brickW) {
    final d = (x - sun.dx).abs() / size.width;
    final breach = 0.07 + 0.12 * ruin;
    if (d < breach) return 0;
    final rise = ((d - breach) / 0.22).clamp(0.0, 1.0);
    final eased = rise * rise * (3 - 2 * rise);
    final i = ((x / brickW).floor() % noise.length + noise.length) % noise.length;
    final rows = (eased * maxRows * (1 - 0.7 * ruin) + noise[i]).round();
    return rows.clamp(0, maxRows);
  }

  void _walls(Canvas canvas, Size size, Offset sun, double base, double brickW, double brickH, double gap) {
    final maxRows = math.max(2, (base / (brickH + gap) * 0.62).floor()).clamp(2, 6);
    final rnd = math.Random(seed);
    final noise = List.generate(64, (_) => rnd.nextDouble() * 2.2 - 1.1);
    final jitter = math.Random(seed + 11);

    for (var r = 0; r < maxRows; r++) {
      final y = base - (r + 1) * brickH - r * gap;
      final offset = r.isOdd ? -brickW / 2 : 0.0;
      for (var x = offset; x < size.width; x += brickW + gap) {
        final cx = x + brickW / 2;
        if (r >= _rowsAt(cx, size, sun, maxRows, noise, brickW)) continue;
        // Pierres un peu irrégulières ; celles du sommet sont parfois écornées.
        final shrink = jitter.nextDouble() * brickH * 0.12;
        final rect = Rect.fromLTWH(x + shrink, y + shrink * 0.5, brickW - shrink * 2, brickH - shrink);
        final tilt = (jitter.nextDouble() - 0.5) * 0.06;
        _stone(canvas, rect, tilt, sun, size, brickH);
      }
    }
  }

  void _stone(Canvas canvas, Rect rect, double tilt, Offset sun, Size size, double brickH) {
    final light = (1 / (1 + ((rect.center - sun).distance / size.width) * 5)).clamp(0.0, 1.0);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(brickH * 0.24));
    canvas.save();
    canvas.translate(rect.center.dx, rect.center.dy);
    canvas.rotate(tilt);
    canvas.translate(-rect.center.dx, -rect.center.dy);
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(_stoneTop, const Color(0xFF8A6C66), light * 0.5)!, _stoneBottom],
        ).createShader(rect),
    );
    // Bord éclairé, du côté du soleil.
    final towardSun = sun.dx < rect.center.dx ? Alignment.centerLeft : Alignment.centerRight;
    canvas.drawRRect(
      rrect.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, brickH * 0.07)
        ..shader = LinearGradient(
          begin: towardSun,
          end: -towardSun,
          colors: [
            _sunMid.withValues(alpha: 0.15 + 0.75 * light),
            Colors.transparent,
          ],
          stops: const [0, 0.6],
        ).createShader(rect),
    );
    canvas.restore();
  }

  void _rubble(Canvas canvas, Size size, Offset sun, double base, double brickH) {
    final rnd = math.Random(seed * 7 + 3);
    final count = (size.width / brickH * (0.35 + 0.9 * ruin)).round();
    for (var i = 0; i < count; i++) {
      // Plus de gravats au pied de la brèche.
      final spread = rnd.nextDouble();
      final side = rnd.nextBool() ? 1 : -1;
      final x = sun.dx + side * spread * spread * size.width * 0.6;
      final y = base - brickH * 0.15 + rnd.nextDouble() * brickH * (0.5 + ruin);
      final s = brickH * (0.35 + rnd.nextDouble() * (0.5 + 0.6 * ruin));
      final rect = Rect.fromCenter(center: Offset(x, y), width: s * (1.2 + rnd.nextDouble() * 0.8), height: s);
      _stone(canvas, rect, (rnd.nextDouble() - 0.5) * 1.2, sun, size, s);
    }
  }

  @override
  bool shouldRepaint(_DawnPainter old) =>
      old.sunX != sunX || old.horizon != horizon || old.ruin != ruin || old.seed != seed || old.sunSize != sunSize;
}

/// En-tête illustré : la scène à droite, fondue dans le fond, le contenu par-dessus.
class DawnHeader extends StatelessWidget {
  const DawnHeader({super.key, required this.child, this.sceneWidth = 1});

  final Widget child;
  final double sceneWidth;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Stack(
      children: [
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: sceneWidth,
              heightFactor: 1,
              child: const DawnIllustration(DawnArt.header),
            ),
          ),
        ),
        // Voile sombre à gauche : le titre reste lisible devant le soleil.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [JColors.background.withValues(alpha: 0.8), JColors.background.withValues(alpha: 0)],
                stops: const [0.2, 0.75],
              ),
            ),
          ),
        ),
        child,
      ],
    ),
  );
}

/// Carte « mise en avant » (verset, citation) : bordure dorée et scène dans le coin.
class DawnCard extends StatelessWidget {
  const DawnCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.sceneWidth = 0.62,
    this.sceneHeight = 0.8,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double sceneWidth;
  final double sceneHeight;

  @override
  Widget build(BuildContext context) => Material(
    color: JColors.amberSurface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: JColors.amberBorder),
    ),
    child: InkWell(
      onTap: onTap,
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.bottomRight,
              child: FractionallySizedBox(
                widthFactor: sceneWidth,
                heightFactor: sceneHeight,
                // Atténuée : le texte de la carte passe par-dessus.
                child: const Opacity(opacity: 0.7, child: DawnIllustration(DawnArt.card)),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    ),
  );
}

/// En-tête d'onglet ou d'écran : sur-titre doré, grand titre, sous-titre,
/// devant la scène de l'aube.
class DawnPageHeader extends StatelessWidget {
  const DawnPageHeader({super.key, this.eyebrow, required this.title, this.subtitle, this.leading});

  final String? eyebrow;
  final String title;
  final String? subtitle;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => DawnHeader(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null) ...[leading!, const SizedBox(height: 12)],
          if (eyebrow != null) ...[
            Text(
              eyebrow!.toUpperCase(),
              style: inter(12, weight: FontWeight.w600, letterSpacing: 1.6, color: JColors.amber),
            ),
            const SizedBox(height: 8),
          ],
          FractionallySizedBox(widthFactor: 0.8, child: Text(title, style: fraunces(30, height: 1.15))),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            FractionallySizedBox(
              widthFactor: 0.7,
              child: Text(
                subtitle!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: inter(14, color: JColors.textMuted, height: 1.45),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Fait déborder [child] de [by] pixels à gauche et à droite : un décor
/// pleine largeur dans une liste qui a des marges.
class Bleed extends SingleChildRenderObjectWidget {
  const Bleed({super.key, this.by = 20, required Widget super.child});

  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBleed(by);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => (renderObject as _RenderBleed).by = by;
}

class _RenderBleed extends RenderShiftedBox {
  _RenderBleed(this._by) : super(null);

  double _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final width = constraints.maxWidth + _by * 2;
    child.layout(constraints.copyWith(minWidth: width, maxWidth: width), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(-_by, 0);
    size = constraints.constrain(Size(constraints.maxWidth, child.size.height));
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (position.dy < 0 || position.dy >= size.height) return false;
    if (hitTestChildren(result, position: position) || hitTestSelf(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
