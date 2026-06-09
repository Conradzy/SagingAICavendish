import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../icons/saging_icons.dart';

class FadeUp extends StatefulWidget {
  const FadeUp({super.key, required this.child, this.delay = Duration.zero});
  final Widget child;
  final Duration delay;

  @override
  State<FadeUp> createState() => _FadeUpState();
}

class _FadeUpState extends State<FadeUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _opacity = CurvedAnimation(parent: _c, curve: const Cubic(0.2, 0.8, 0.2, 1));
    _offset = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(_opacity);
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}

class PulseRing extends StatefulWidget {
  const PulseRing({super.key, required this.child, this.size = 140});
  final Widget child;
  final double size;

  @override
  State<PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<PulseRing> with SingleTickerProviderStateMixin {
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
      builder: (context, child) {
        final scale = 1 + (_c.value * 0.15);
        final opacity = 0.6 - (_c.value * 0.3);
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: scale,
              child: Container(
                width: widget.size + 24,
                height: widget.size + 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: opacity * 0.65), width: 2),
                ),
              ),
            ),
            child!,
          ],
        );
      },
      child: widget.child,
    );
  }
}

class SpinLoader extends StatelessWidget {
  const SpinLoader({super.key, this.size = 32, this.color = Colors.white});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 3,
        color: color,
        backgroundColor: color.withValues(alpha: 0.3),
      ),
    );
  }
}

class ShimmerBackground extends StatefulWidget {
  const ShimmerBackground({super.key, required this.child});
  final Widget child;

  @override
  State<ShimmerBackground> createState() => _ShimmerBackgroundState();
}

class _ShimmerBackgroundState extends State<ShimmerBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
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
      builder: (context, child) {
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + _c.value * 2, 0),
              end: Alignment(1 + _c.value * 2, 1),
              colors: const [
                Color(0xFFF7C948),
                Color(0xFFFFD166),
                Color(0xFF2ECC71),
                Color(0xFF0EAD69),
                Color(0xFFF7C948),
              ],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.tab, required this.onTab});
  final String tab;
  final ValueChanged<String> onTab;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            border: const Border(top: BorderSide(color: AppColors.gray100)),
          ),
          child: Row(
            children: [
              _NavTab(
                label: 'Home',
                active: tab == 'home',
                onTap: () => onTab('home'),
                icon: (color, stroke) => IconHome(size: 22, color: color, stroke: stroke),
              ),
              _NavTab(
                label: 'Scan',
                active: tab == 'scan',
                onTap: () => onTab('scan'),
                icon: (color, stroke) => IconScan(size: 22, color: color, stroke: stroke),
              ),
              _NavTab(
                label: 'History',
                active: tab == 'history',
                onTap: () => onTab('history'),
                icon: (color, stroke) => IconHistory(size: 22, color: color),
              ),
              _NavTab(
                label: 'Profile',
                active: tab == 'profile',
                onTap: () => onTab('profile'),
                icon: (color, stroke) => IconUser(size: 22, color: color, stroke: stroke),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _NavIconBuilder = Widget Function(Color color, double stroke);

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final _NavIconBuilder icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.gEmerald : AppColors.gray400;
    final stroke = active ? 2.2 : 1.8;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 7,
                child: active
                    ? Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: 32,
                          height: 3,
                          decoration: BoxDecoration(
                            gradient: AppColors.gradButton,
                            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
                          ),
                        ),
                      )
                    : null,
              ),
              icon(color, stroke),
              const SizedBox(height: 3),
              Text(label, style: AppTypography.poppins(size: 11, weight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.onPressed, required this.child});
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: AppColors.gradButton,
            borderRadius: BorderRadius.circular(18),
            boxShadow: AppColors.shadowGlow,
          ),
          child: DefaultTextStyle(
            style: AppTypography.poppins(size: 16, weight: FontWeight.w700, color: Colors.white),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [child]),
          ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.onPressed, required this.child});
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: AppColors.gray200, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
      ),
      child: DefaultTextStyle(
        style: AppTypography.poppins(size: 15, weight: FontWeight.w600, color: AppColors.ink),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [child]),
      ),
    );
  }
}

class SagingInput extends StatelessWidget {
  const SagingInput({
    super.key,
    required this.controller,
    this.hint,
    this.leading,
    this.obscure = false,
    this.suffix,
    this.paddingLeft = 46,
  });

  final TextEditingController controller;
  final String? hint;
  final Widget? leading;
  final bool obscure;
  final Widget? suffix;
  final double paddingLeft;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
      alignment: Alignment.centerRight,
      children: [
        TextField(
          controller: controller,
          obscureText: obscure,
          style: AppTypography.poppins(size: 15, color: AppColors.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.poppins(size: 15, color: AppColors.gray400),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.fromLTRB(paddingLeft, 14, suffix != null ? 46 : 16, 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.gray200, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.gEmerald, width: 1.5),
            ),
          ),
        ),
        if (leading != null)
          Positioned(left: 16, child: IconTheme(data: const IconThemeData(color: AppColors.gray600, size: 20), child: leading!)),
        if (suffix != null) Positioned(right: 14, child: suffix!),
      ],
    ),
    );
  }
}

class SagingCard extends StatelessWidget {
  const SagingCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.gradient, this.border});
  final Widget child;
  final EdgeInsets padding;
  final Gradient? gradient;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? Colors.white : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        border: border ?? Border.all(color: const Color(0x0A14532D)),
        boxShadow: AppColors.shadowMd,
      ),
      child: child,
    );
  }
}

class ConfidenceBar extends StatelessWidget {
  const ConfidenceBar({super.key, required this.value, this.color});
  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: SizedBox(
        height: 8,
        child: Stack(
          children: [
            Container(color: AppColors.gDark.withValues(alpha: 0.1)),
            FractionallySizedBox(
              widthFactor: (value / 100).clamp(0, 1),
              child: Container(
                decoration: BoxDecoration(
                  gradient: color != null ? null : AppColors.gradButton,
                  color: color,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.color = AppColors.gEmerald, this.bg, this.icon});
  final String label;
  final Color color;
  final Color? bg;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg ?? AppColors.gEmerald.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[icon!, const SizedBox(width: 5)],
          Text(label, style: AppTypography.poppins(size: 11, weight: FontWeight.w700, color: color, letterSpacing: 0.2)),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.value, required this.label, required this.icon, this.accent = AppColors.gEmerald, this.bg});
  final String value;
  final String label;
  final Widget icon;
  final Color accent;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x0A14532D)),
        boxShadow: AppColors.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: bg ?? AppColors.gEmerald.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconTheme(data: IconThemeData(color: accent, size: 18), child: icon),
          ),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.poppins(size: 22, weight: FontWeight.w800, color: AppColors.ink, height: 1)),
          const SizedBox(height: 4),
          Text(label, style: AppTypography.poppins(size: 11.5, weight: FontWeight.w500, color: AppColors.gray600, height: 1.3)),
        ],
      ),
    );
  }
}

class SagingToggle extends StatelessWidget {
  const SagingToggle({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 26,
        decoration: BoxDecoration(
          gradient: value ? AppColors.gradButton : null,
          color: value ? null : AppColors.gray200,
          borderRadius: BorderRadius.circular(100),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.all(3),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 1))],
            ),
          ),
        ),
      ),
    );
  }
}

class BackButtonCircle extends StatelessWidget {
  const BackButtonCircle({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.gray200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: const SizedBox(width: 42, height: 42, child: IconBack(size: 20)),
      ),
    );
  }
}

class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.background,
    required this.body,
    this.bottomNav,
    this.safeTop = true,
  });

  final Color background;
  final Widget body;
  final Widget? bottomNav;
  final bool safeTop;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: background,
      child: Material(
        color: background,
        child: SafeArea(
          top: safeTop,
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(child: body),
              if (bottomNav != null)
                Positioned(left: 0, right: 0, bottom: 0, child: bottomNav!),
            ],
          ),
        ),
      ),
    );
  }
}
