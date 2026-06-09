import 'dart:io';

import 'package:flutter/material.dart';

/// Shows the cropped scan image exactly as captured (no extra zoom or overlay).
class ScanImagePreview extends StatelessWidget {
  const ScanImagePreview({super.key, required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.file(
        File(imagePath),
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }
}
