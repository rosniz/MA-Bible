import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';

/// Fond de l'écran de démarrage Android (res/values/colors.xml, jericho_night).
const launchNight = Color(0xFF050618);

/// Taille du logo sur l'écran de démarrage Android : 608 px dans une icône de 1152 px = 152 dp.
const _markSize = 152.0;

/// Suite de l'écran de démarrage : le logo reprend exactement là où Android le laisse,
/// monte dans une lueur d'aube, le nom et la devise apparaissent, puis tout s'efface
/// sur l'application, qui se prépare pendant ce temps en dessous.
class LaunchIntro extends StatefulWidget {
  const LaunchIntro({super.key, required this.child});

  final Widget child;

  @override
  State<LaunchIntro> createState() => _LaunchIntroState();
}

class _LaunchIntroState extends State<LaunchIntro> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))
    ..forward().whenComplete(() {
      if (mounted) setState(() => _done = true);
    });
  bool _done = false;

  CurvedAnimation _part(double from, double to, Curve curve) => CurvedAnimation(
    parent: _c,
    curve: Interval(from, to, curve: curve),
  );

  late final _rise = _part(0.06, 0.42, Curves.easeOutCubic);
  late final _glow = _part(0.04, 0.45, Curves.easeOut);
  late final _name = _part(0.22, 0.5, Curves.easeOutCubic);
  late final _motto = _part(0.32, 0.58, Curves.easeOut);
  // D'abord le logo et le texte s'effacent, puis le fond s'ouvre sur l'application.
  late final _fade = _part(0.76, 0.9, Curves.easeIn);
  late final _out = _part(0.86, 1, Curves.easeOut);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        AnimatedBuilder(
          animation: _c,
          builder: (context, _) => IgnorePointer(
            ignoring: _out.value > 0.5,
            child: Opacity(
              opacity: 1 - _out.value,
              child: _Scene(
                rise: _rise.value,
                glow: _glow.value,
                name: _name.value,
                motto: _motto.value,
                fade: _fade.value,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Scene extends StatelessWidget {
  const _Scene({required this.rise, required this.glow, required this.name, required this.motto, required this.fade});

  final double rise;
  final double glow;
  final double name;
  final double motto;
  final double fade;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final logoScale = 1 - 0.18 * rise;
    final lift = -64 * rise;
    return Material(
      color: launchNight,
      child: Opacity(
        opacity: 1 - fade,
        child: Transform.scale(
          scale: 1 + 0.05 * fade,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Lueur d'aube derrière le soleil.
              Transform.translate(
                offset: Offset(0, lift - 14),
                child: Opacity(
                  opacity: glow,
                  child: Container(
                    width: 420 + 120 * glow,
                    height: 420 + 120 * glow,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0x55F2B544), Color(0x22E07A3C), Color(0x00050618)],
                        stops: [0, 0.45, 1],
                      ),
                    ),
                  ),
                ),
              ),
              // Le logo, à la place et à la taille exactes de celui d'Android au départ.
              Transform.translate(
                offset: Offset(0, lift),
                child: Transform.scale(
                  scale: logoScale,
                  child: Image.asset(
                    'assets/brand/mark_transparent_512.png',
                    width: _markSize,
                    height: _markSize,
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, lift + _markSize * logoScale / 2 + 34 + 18 * (1 - name)),
                child: Opacity(
                  opacity: name,
                  child: Text(l10n.appName, style: fraunces(44, color: JColors.text).copyWith(letterSpacing: 0.5)),
                ),
              ),
              Transform.translate(
                offset: Offset(0, lift + _markSize * logoScale / 2 + 86 + 12 * (1 - motto)),
                child: Opacity(
                  opacity: motto,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      l10n.welcomeTagline,
                      textAlign: TextAlign.center,
                      style: inter(15, color: JColors.amber, weight: FontWeight.w500).copyWith(letterSpacing: 0.3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
