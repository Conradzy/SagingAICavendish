import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../icons/saging_icons.dart';

/// App logomark: gradient rounded square + banana glyph (matches SagingAI design).
class SagingLogoMark extends StatelessWidget {
  const SagingLogoMark({
    super.key,
    this.size = 64,
    this.radius,
    this.iconSize,
    this.iconColor = AppColors.cream,
    this.border,
    this.shadow,
  });

  final double size;
  final double? radius;
  final double? iconSize;
  final Color iconColor;
  final BoxBorder? border;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? size * 0.31;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.gradButton,
        borderRadius: BorderRadius.circular(r),
        border: border,
        boxShadow: shadow ?? AppColors.shadowGlow,
      ),
      child: Center(
        child: BananaIcon(size: iconSize ?? size * 0.56, color: iconColor),
      ),
    );
  }
}

/// "SagingAI" wordmark with gradient on "AI".
class SagingWordmark extends StatelessWidget {
  const SagingWordmark({
    super.key,
    this.fontSize = 42,
    this.light = false,
  });

  final double fontSize;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final baseColor = light ? Colors.white : AppColors.ink;
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: AppTypography.display(fontSize, color: baseColor),
        children: [
          const TextSpan(text: 'Saging'),
          TextSpan(
            text: 'AI',
            style: AppTypography.display(fontSize, color: light ? AppColors.cream : AppColors.gEmerald).copyWith(
              foreground: Paint()
                ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: light
                      ? [const Color(0xFFFFF8E7), AppColors.yBanana]
                      : [AppColors.yBanana, AppColors.gEmerald],
                ).createShader(Rect.fromLTWH(0, 0, fontSize * 0.9, fontSize * 1.1)),
            ),
          ),
        ],
      ),
    );
  }
}
