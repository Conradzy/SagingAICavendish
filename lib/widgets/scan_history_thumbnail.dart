import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/theme/app_colors.dart';
import 'banana_shot.dart';

/// Thumbnail for a history row: scan photo when available, else stage art.
class ScanHistoryThumbnail extends StatelessWidget {
  const ScanHistoryThumbnail({
    super.key,
    required this.item,
    this.size = 64,
    this.borderRadius = 14,
  });

  final ScanHistoryItem item;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final local = item.localImagePath;
    if (local != null && local.isNotEmpty && File(local).existsSync()) {
      return _frame(
        ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Image.file(File(local), width: size, height: size, fit: BoxFit.cover),
        ),
      );
    }

    final url = item.imageUrl;
    if (url != null && url.isNotEmpty) {
      return _frame(
        ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: CachedNetworkImage(
            imageUrl: url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            placeholder: (context, url) => _placeholder(),
            errorWidget: (context, url, error) => BananaShot(stage: item.stage, size: size),
          ),
        ),
      );
    }

    return _frame(BananaShot(stage: item.stage, size: size));
  }

  Widget _frame(Widget child) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: AppColors.gray200),
        ),
        child: child,
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      color: AppColors.gray100,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gEmerald),
      ),
    );
  }
}
