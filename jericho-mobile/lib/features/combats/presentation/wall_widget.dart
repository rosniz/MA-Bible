import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';

/// La muraille du combat : une pierre par jour. Les pierres tombent du haut
/// vers le bas au fil des jours accomplis, et la lumière de l'aube passe
/// par les brèches. Le changement de nombre de pierres est animé.
class JerichoWall extends StatelessWidget {
  const JerichoWall({super.key, required this.stones, required this.fallen, this.seed = 0, this.height = 170});

  final int stones;
  final int fallen;
  final int seed;
  final double height;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: fallen.toDouble()),
    duration: const Duration(milliseconds: 1400),
    curve: Curves.easeInCubic,
    builder: (context, value, _) => SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRect(
        child: CustomPaint(
          painter: _WallPainter(stones: stones, fallen: value, seed: seed),
        ),
      ),
    ),
  );
}

class _WallPainter extends CustomPainter {
  _WallPainter({required this.stones, required this.fallen, required this.seed});

  final int stones;
  final double fallen;
  final int seed;

  static int columnsFor(int n) => n <= 7 ? 4 : (n <= 21 ? 6 : 8);

  @override
  void paint(Canvas canvas, Size size) {
    if (stones <= 0) return;
    final cols = columnsFor(stones);
    final rows = (stones / cols).ceil();
    const gap = 4.0;
    final stoneH = math.min(34.0, (size.height - gap * (rows - 1)) / rows);
    final wallH = rows * stoneH + (rows - 1) * gap;
    final stoneW = math.min(size.width * 0.8 / cols, stoneH * 2.1);
    final wallW = cols * stoneW + (cols - 1) * gap;
    final left = (size.width - wallW) / 2;
    final top = size.height - wallH;
    final progress = (fallen / stones).clamp(0.0, 1.0);

    // Lueur de l'aube derrière la muraille : elle grandit avec les brèches.
    final glowCenter = Offset(size.width / 2, top + wallH * 0.35);
    canvas.drawCircle(
      glowCenter,
      size.width * (0.25 + 0.35 * progress),
      Paint()
        ..shader = RadialGradient(
          colors: [
            JColors.amber.withValues(alpha: 0.03 + 0.40 * progress),
            JColors.amber.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: size.width * 0.6)),
    );

    // Position de chaque pierre, de bas en haut ; la rangée du haut peut être
    // incomplète (créneaux), elle est alors centrée.
    final slots = <Rect>[];
    for (var r = 0; r < rows; r++) {
      final inRow = math.min(cols, stones - r * cols);
      final offset = (r.isOdd ? stoneW / 2 : 0) + (cols - inRow) * (stoneW + gap) / 2;
      final y = top + wallH - (r + 1) * stoneH - r * gap;
      for (var c = 0; c < inRow; c++) {
        final x = left + offset + c * (stoneW + gap) - (r.isOdd ? stoneW / 4 : 0);
        slots.add(Rect.fromLTWH(x, y, stoneW, stoneH));
      }
    }

    // Ordre de chute : rangée du haut d'abord, ordre mélangé dans la rangée.
    final rnd = math.Random(seed);
    final order = <int>[];
    for (var r = rows - 1; r >= 0; r--) {
      final rowSlots = [for (var i = r * cols; i < math.min(stones, (r + 1) * cols); i++) i]..shuffle(rnd);
      order.addAll(rowSlots);
    }
    final fallIndex = {for (var i = 0; i < order.length; i++) order[i]: i};

    final jitter = math.Random(seed + 7);
    for (var i = 0; i < slots.length; i++) {
      final rect = slots[i].deflate(jitter.nextDouble() * 1.5);
      final t = (fallen - fallIndex[i]!).clamp(0.0, 1.0); // 0 = debout, 1 = tombée
      _ghost(canvas, slots[i], t);
      if (t < 1) _stone(canvas, rect, t, jitter.nextBool() ? 1 : -1);
    }
  }

  /// Emplacement vide : un contour discret, éclairé par l'aube.
  void _ghost(Canvas canvas, Rect rect, double t) {
    if (t == 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(6)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = JColors.amber.withValues(alpha: 0.22 * t),
    );
  }

  void _stone(Canvas canvas, Rect rect, double t, int direction) {
    canvas.save();
    // Chute : la pierre glisse vers le bas, pivote et s'efface.
    canvas.translate(rect.center.dx + direction * 6 * t, rect.center.dy + 26 * t * t);
    canvas.rotate(direction * 0.35 * t);
    final local = Rect.fromCenter(center: Offset.zero, width: rect.width, height: rect.height);
    final rrect = RRect.fromRectAndRadius(local, const Radius.circular(6));
    final alpha = 1 - t;
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF4A4566).withValues(alpha: alpha),
            JColors.stone.withValues(alpha: alpha),
          ],
        ).createShader(local),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF57517A).withValues(alpha: 0.6 * alpha),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WallPainter old) => old.fallen != fallen || old.stones != stones || old.seed != seed;
}
