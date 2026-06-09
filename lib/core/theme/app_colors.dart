import 'package:flutter/material.dart';

class AppColors {
  static const yPrimary = Color(0xFFF7C948);
  static const yBanana = Color(0xFFFFD166);
  static const gLeaf = Color(0xFF2ECC71);
  static const gEmerald = Color(0xFF0EAD69);
  static const gDark = Color(0xFF14532D);
  static const gSoft = Color(0xFFE9F9E5);
  static const cream = Color(0xFFFFF8E7);
  static const paper = Color(0xFFFFFCF5);
  static const gray50 = Color(0xFFF7F7F4);
  static const gray100 = Color(0xFFEFEFEA);
  static const gray200 = Color(0xFFE3E3DC);
  static const gray400 = Color(0xFF9CA39A);
  static const gray600 = Color(0xFF5F6660);
  static const ink = Color(0xFF1E1E1E);
  static const inkSoft = Color(0xFF2A2F2B);
  static const red = Color(0xFFE74C3C);
  static const orange = Color(0xFFF39C12);
  static const captureBg = Color(0xFF0A0D0B);
  static const stageBg = Color(0xFF0E120F);

  static const gradPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD166), Color(0xFF2ECC71)],
  );

  static const gradButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF7C948), Color(0xFF0EAD69)],
  );

  static const gradDark = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF14532D), Color(0xFF0EAD69)],
  );

  static const gradSoft = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF8E7), Color(0xFFE9F9E5)],
  );

  static List<BoxShadow> shadowSm = [
    BoxShadow(
      color: const Color(0xFF14532D).withValues(alpha: 0.06),
      offset: const Offset(0, 1),
      blurRadius: 3,
    ),
    BoxShadow(
      color: const Color(0xFF14532D).withValues(alpha: 0.04),
      offset: const Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  static List<BoxShadow> shadowMd = [
    BoxShadow(
      color: const Color(0xFF14532D).withValues(alpha: 0.08),
      offset: const Offset(0, 4),
      blurRadius: 14,
    ),
    BoxShadow(
      color: const Color(0xFF14532D).withValues(alpha: 0.04),
      offset: const Offset(0, 2),
      blurRadius: 4,
    ),
  ];

  static List<BoxShadow> shadowGlow = [
    BoxShadow(
      color: const Color(0xFFF7C948).withValues(alpha: 0.55),
      offset: const Offset(0, 14),
      blurRadius: 36,
      spreadRadius: -10,
    ),
    BoxShadow(
      color: const Color(0xFF0EAD69).withValues(alpha: 0.4),
      offset: const Offset(0, 8),
      blurRadius: 20,
      spreadRadius: -10,
    ),
  ];
}
