import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'decorative_leaf.dart';
import 'splash_glass_logo.dart';

/// 1024×1024 launcher artwork matching the splash screen logomark.
class LauncherIconArt extends StatelessWidget {
  const LauncherIconArt({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 1024,
      height: 1024,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.gradPrimary),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(top: -80, right: -120, child: DecorativeLeaf(size: 700)),
            Positioned(
              bottom: -100,
              left: -140,
              child: DecorativeLeaf(size: 650, rotation: math.pi),
            ),
            Center(child: SplashGlassLogoStatic(size: 700, exportMode: true)),
          ],
        ),
      ),
    );
  }
}
