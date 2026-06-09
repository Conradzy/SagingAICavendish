import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../icons/saging_icons.dart';
import 'banana_shot.dart';
import 'saging_widgets.dart';

/// Onboarding slide 1 — phone scan + leaf badge (OnboardArt1).
class OnboardArtDisease extends StatefulWidget {
  const OnboardArtDisease({super.key});

  @override
  State<OnboardArtDisease> createState() => _OnboardArtDiseaseState();
}

class _OnboardArtDiseaseState extends State<OnboardArtDisease> with SingleTickerProviderStateMixin {
  late final AnimationController _scan;

  @override
  void initState() {
    super.initState();
    _scan = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.gLeaf.withValues(alpha: 0.25), AppColors.gLeaf.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            top: 60,
            child: AnimatedBuilder(
              animation: _scan,
              builder: (context, _) {
                return Transform.translate(
                  offset: Offset(0, 80 * _scan.value),
                  child: Opacity(
                    opacity: 1 - (_scan.value * 0.6),
                    child: Container(
                      width: 120,
                      height: 2,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, AppColors.yBanana, Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned.fill(
            child: Align(
              alignment: const Alignment(-0.12, 0),
              child: Transform.rotate(
                angle: -0.14,
                child: Container(
                  width: 110,
                  height: 170,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D2521),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 40,
                        offset: const Offset(0, 20),
                        spreadRadius: -10,
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            height: 8,
                            width: double.infinity,
                            constraints: const BoxConstraints(maxWidth: 999),
                            child: FractionallySizedBox(
                              widthFactor: 0.6,
                              alignment: Alignment.centerLeft,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.gEmerald,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.gLeaf.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(child: LeafIcon(size: 42)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.yBanana,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 6,
                          width: double.infinity,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: 0.7,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.yBanana.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 6,
            top: 24,
            child: Transform.rotate(
              angle: 0.21,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.gLeaf, AppColors.gDark],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gDark.withValues(alpha: 0.5),
                      blurRadius: 30,
                      offset: const Offset(0, 14),
                      spreadRadius: -10,
                    ),
                  ],
                ),
                child: const Center(child: LeafIcon(size: 48, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Onboarding slide 2 — ripeness grid (OnboardArt2).
class OnboardArtRipeness extends StatelessWidget {
  const OnboardArtRipeness({super.key});

  static const _stages = [
    ('unripe', 'Unripe'),
    ('partial', 'Turning'),
    ('ripe', 'Ripe'),
    ('overripe', 'Overripe'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 240,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.yBanana.withValues(alpha: 0.3), AppColors.yBanana.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: _StageTile(stage: _stages[0].$1, label: _stages[0].$2)),
                      const SizedBox(width: 10),
                      Expanded(child: _StageTile(stage: _stages[1].$1, label: _stages[1].$2)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: _StageTile(stage: _stages[2].$1, label: _stages[2].$2)),
                      const SizedBox(width: 10),
                      Expanded(child: _StageTile(stage: _stages[3].$1, label: _stages[3].$2)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({required this.stage, required this.label});
  final String stage;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(child: Center(child: BananaShot(stage: stage, size: 62))),
              const SizedBox(height: 4),
              Text(label, style: AppTypography.poppins(size: 10, weight: FontWeight.w700, color: AppColors.gDark)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Onboarding slide 3 — recommendation card (OnboardArt3).
class OnboardArtSmart extends StatelessWidget {
  const OnboardArtSmart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.gEmerald.withValues(alpha: 0.25), AppColors.gEmerald.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 200,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.gDark.withValues(alpha: 0.06)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gDark.withValues(alpha: 0.25),
                    blurRadius: 50,
                    offset: const Offset(0, 20),
                    spreadRadius: -10,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.gLeaf.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const IconCheck(size: 20, color: AppColors.gEmerald),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ripe — Cavendish', style: AppTypography.section(13)),
                          Text('96.8% confidence', style: AppTypography.mono(size: 10)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const ConfidenceBar(value: 96),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(12)),
                    child: Text.rich(
                      TextSpan(
                        style: AppTypography.body(11, color: AppColors.gDark, height: 1.45),
                        children: const [
                          TextSpan(text: 'Best use: ', style: TextStyle(fontWeight: FontWeight.w700)),
                          TextSpan(text: 'Ready for eating or selling. Consume soon for best quality.'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.gEmerald,
                borderRadius: BorderRadius.circular(100),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gEmerald.withValues(alpha: 0.5),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                    spreadRadius: -6,
                  ),
                ],
              ),
              child: Text('● Healthy', style: AppTypography.poppins(size: 10, weight: FontWeight.w700, color: Colors.white)),
            ),
          ),
          Positioned(
            bottom: 8,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.gDark.withValues(alpha: 0.06)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gDark.withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                    spreadRadius: -6,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconSparkle(size: 10, color: AppColors.yPrimary),
                  const SizedBox(width: 4),
                  Text('AI tip', style: AppTypography.poppins(size: 10, weight: FontWeight.w700, color: AppColors.gDark)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
