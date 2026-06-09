import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';

/// Profile avatar — Google photo when available, otherwise initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.size = 46,
    this.radius = 14,
    this.fontSize,
    this.showShadow = true,
  });

  final UserProfile user;
  final double size;
  final double radius;
  final double? fontSize;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final initialsStyle = AppTypography.poppins(
      size: fontSize ?? size * 0.38,
      weight: FontWeight.w800,
      color: Colors.white,
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: user.hasPhoto ? null : AppColors.gradButton,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: showShadow ? AppColors.shadowGlow : null,
        color: user.hasPhoto ? AppColors.gray200 : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: user.hasPhoto
          ? Image.network(
              user.photoUrl!,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (context, error, stackTrace) => _Initials(user: user, initialsStyle: initialsStyle),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Center(
                  child: SizedBox(
                    width: size * 0.35,
                    height: size * 0.35,
                    child: const CircularProgressIndicator(strokeWidth: 2, color: AppColors.gEmerald),
                  ),
                );
              },
            )
          : _Initials(user: user, initialsStyle: initialsStyle),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.user, required this.initialsStyle});

  final UserProfile user;
  final TextStyle initialsStyle;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(user.initials, style: initialsStyle));
  }
}
