import 'dart:ui' show Color;

import '../core/scan_models.dart';
import '../core/theme/app_colors.dart';

class ScanResultMapper {
  static DiseaseResultView toDiseaseView(ScanInferenceResult r) {
    final key = r.labelKey;
    if (r.mode == 'fruit') {
      if (key == 'healthy') {
        return DiseaseResultView(
          name: 'No Visible Defects',
          conf: r.confidence,
          severity: 'Class A',
          part: 'Cavendish fruit — surface clean',
          rec: 'Premium export grade. Suitable for cold-chain export.',
          accent: AppColors.gEmerald,
          grade: 'A',
        );
      }
      if (key == 'fruit_scarring') {
        return DiseaseResultView(
          name: 'Surface Bruising & Scarring',
          conf: r.confidence,
          severity: 'Class B',
          part: 'Cavendish fruit — peel surface',
          rec: 'Local market grade. Sell within 2–3 days.',
          accent: AppColors.orange,
          grade: 'B',
        );
      }
    }

    switch (key) {
      case 'healthy':
        return DiseaseResultView(
          name: 'Healthy',
          conf: r.confidence,
          severity: 'Safe',
          part: 'Banana leaf — no visible symptoms',
          rec: 'No action needed. Continue routine monitoring.',
          accent: AppColors.gEmerald,
        );
      case 'black_sigatoka':
        return DiseaseResultView(
          name: 'Black Sigatoka',
          conf: r.confidence,
          severity: 'High Risk',
          part: 'Banana leaf — foliar lesions',
          rec: 'Remove heavily infected leaves. Apply recommended fungicide.',
          accent: AppColors.red,
        );
      case 'panama_wilt':
        return DiseaseResultView(
          name: 'Panama Wilt',
          conf: r.confidence,
          severity: 'High Risk',
          part: 'Banana plant — vascular wilt symptoms',
          rec: 'Isolate affected mats. Avoid moving soil or suckers from infected areas.',
          accent: AppColors.red,
        );
      case 'anthracnose':
        return DiseaseResultView(
          name: 'Anthracnose',
          conf: r.confidence,
          severity: 'Moderate',
          part: 'Banana leaf or fruit — anthracnose lesions',
          rec: 'Improve airflow and sanitation. Monitor spread weekly.',
          accent: AppColors.orange,
        );
      case 'fruit_scarring':
        return DiseaseResultView(
          name: 'Fruit Surface Defect',
          conf: r.confidence,
          severity: 'Moderate',
          part: 'Cavendish fruit — peel damage',
          rec: 'Switch to Fruit defect scan for grading details.',
          accent: AppColors.orange,
        );
      default:
        return DiseaseResultView(
          name: r.displayName,
          conf: r.confidence,
          severity: 'Review',
          part: 'Cavendish scan',
          rec: 'Retake photo with better lighting and focus.',
          accent: AppColors.gray600,
        );
    }
  }

  static RipenessResultView toRipenessView(ScanInferenceResult r) {
    final key = r.labelKey;
    switch (key) {
      case 'unripe':
        return RipenessResultView(
          stage: 'unripe',
          label: 'Unripe',
          conf: r.confidence,
          severity: 'Not ready',
          rec: 'Wait 3–5 days. Store at room temperature away from ethylene sources.',
          accent: const Color(0xFF7CB342),
        );
      case 'ripe':
        return RipenessResultView(
          stage: 'ripe',
          label: 'Ripe',
          conf: r.confidence,
          severity: 'Optimal',
          rec: 'Best for fresh consumption and local sale. Harvest or sell soon.',
          accent: AppColors.gEmerald,
        );
      case 'overripe':
        return RipenessResultView(
          stage: 'overripe',
          label: 'Overripe',
          conf: r.confidence,
          severity: 'Sell soon',
          rec: 'Process within 24 hours — ideal for banana chips or puree.',
          accent: const Color(0xFFF7C948),
        );
      case 'rotten':
        return RipenessResultView(
          stage: 'rotten',
          label: 'Rotten',
          conf: r.confidence,
          severity: 'Discard',
          rec: 'Do not mix with healthy fruit. Remove from storage immediately.',
          accent: AppColors.red,
        );
      default:
        return RipenessResultView(
          stage: 'ripe',
          label: r.displayName,
          conf: r.confidence,
          severity: 'Review',
          rec: 'Retake photo in even lighting.',
          accent: AppColors.gray600,
        );
    }
  }

  static String historySeverity(ScanInferenceResult r) {
    if (r.isRipenessKind) {
      if (r.labelKey == 'rotten') return 'High';
      if (r.labelKey == 'overripe') return 'Moderate';
      return 'Safe';
    }
    final view = toDiseaseView(r);
    if (view.severity.contains('High')) return 'High';
    if (view.severity == 'Safe' || view.severity.startsWith('Class A')) return 'Safe';
    return 'Moderate';
  }

  static int historyAccent(ScanInferenceResult r) {
    if (r.isRipenessKind) {
      return toRipenessView(r).accent.toARGB32();
    }
    return toDiseaseView(r).accent.toARGB32();
  }
}
