import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../icons/saging_icons.dart';

/// Frosted glass logomark on splash (screens-onboarding.jsx).
class SplashGlassLogo extends StatelessWidget {
  const SplashGlassLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const SplashGlassLogoStatic(animated: true);
  }
}

/// Same logomark; [animated] false for launcher PNG export.
class SplashGlassLogoStatic extends StatelessWidget {
  const SplashGlassLogoStatic({
    super.key,
    this.size = 144,
    this.animated = false,
    this.exportMode = false,
  });

  final double size;
  final bool animated;
  final bool exportMode;

  @override
  Widget build(BuildContext context) {
    final ring = size;
    final glass = size * (120 / 144);
    final radius = size * (36 / 144);
    final icon = size * (60 / 144);
    final borderW = size * (1.5 / 144);

    return SizedBox(
      width: ring,
      height: ring,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (animated)
            _SplashPulseRing(size: ring)
          else
            Container(
              width: ring,
              height: ring,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * (48 / 144)),
                border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: size * (2 / 144)),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: _glassTile(
              exportMode: exportMode,
              glass: glass,
              radius: radius,
              borderW: borderW,
              size: size,
              icon: icon,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _glassTile({
  required bool exportMode,
  required double glass,
  required double radius,
  required double borderW,
  required double size,
  required double icon,
}) {
  final tile = Container(
    width: glass,
    height: glass,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: exportMode ? 0.28 : 0.18),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: borderW),
      boxShadow: [
        BoxShadow(
          color: AppColors.gDark.withValues(alpha: 0.4),
          blurRadius: size * (60 / 144),
          offset: Offset(0, size * (30 / 144)),
          spreadRadius: size * (-20 / 144),
        ),
      ],
    ),
    child: Center(child: BananaIcon(size: icon, color: AppColors.cream)),
  );
  if (exportMode) return tile;
  return BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
    child: tile,
  );
}

class _SplashPulseRing extends StatefulWidget {
  const _SplashPulseRing({this.size = 144});

  final double size;

  @override
  State<_SplashPulseRing> createState() => _SplashPulseRingState();
}

class _SplashPulseRingState extends State<_SplashPulseRing> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final scale = 1 + (_c.value * 0.15);
        final opacity = 0.6 - (_c.value * 0.3);
        final s = widget.size;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(s * (48 / 144)),
              border: Border.all(color: Colors.white.withValues(alpha: opacity), width: s * (2 / 144)),
            ),
          ),
        );
      },
    );
  }
}
