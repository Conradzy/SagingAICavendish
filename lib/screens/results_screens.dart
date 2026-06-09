import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'dart:io';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/scan_models.dart';
import '../core/theme/app_colors.dart';
import '../services/scan_result_mapper.dart';
import '../core/theme/app_typography.dart';
import '../icons/saging_icons.dart';
import '../widgets/banana_shot.dart';
import '../widgets/scan_history_thumbnail.dart';
import '../widgets/saging_widgets.dart';

class ResultDiseaseScreen extends StatefulWidget {
  const ResultDiseaseScreen({super.key});

  @override
  State<ResultDiseaseScreen> createState() => _ResultDiseaseScreenState();
}

class _ResultDiseaseScreenState extends State<ResultDiseaseScreen> {
  bool saved = false;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final mode = app.params['mode'] as String? ?? 'leaf';
    final scan = app.lastScan;
    final imagePath = app.lastScanImagePath;
    final result = scan != null
        ? ScanResultMapper.toDiseaseView(scan)
        : _diseaseFallback(mode);

    if (!saved && scan != null) {
      saved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        app.addHistory(
          ScanHistoryItem(
            kind: 'disease',
            label: result.name,
            confidence: result.conf,
            severity: ScanResultMapper.historySeverity(scan),
            stage: mode == 'fruit' ? 'fruit' : 'leaf',
            scanMode: mode,
            when: 'Just now',
            accent: ScanResultMapper.historyAccent(scan),
          ),
          imagePath: imagePath,
        );
      });
    }

    return ScreenScaffold(
      background: AppColors.cream,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BackButtonCircle(onTap: () => app.go('dashboard')),
                Expanded(child: Text(mode == 'fruit' ? 'Fruit Defect Result' : 'Disease Result', style: AppTypography.section(15), textAlign: TextAlign.center)),
                Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.gray200),
                  ),
                  child: const SizedBox(width: 42, height: 42, child: Icon(Icons.share_outlined, size: 20)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (scan?.wrongModeHint != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.orange.withValues(alpha: 0.3)),
                ),
                child: Text(scan!.wrongModeHint!, style: AppTypography.body(13, color: AppColors.gDark)),
              ),
              const SizedBox(height: 12),
            ],
            Stack(
              children: [
                SizedBox(
                  width: 240,
                  height: 240,
                  child: imagePath != null && File(imagePath).existsSync()
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(File(imagePath), width: 240, height: 240, fit: BoxFit.cover),
                        )
                      : BananaShot(stage: mode == 'fruit' ? 'ripe' : 'leaf', size: 240),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(100)),
                    child: Text('scan #${100 + DateTime.now().millisecond % 900}', style: AppTypography.mono(size: 10, color: Colors.white)),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(color: result.accent, borderRadius: BorderRadius.circular(100)),
                    child: Text(result.severity.toUpperCase(), style: AppTypography.poppins(size: 11, weight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SagingCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mode == 'fruit' ? 'DETECTED CONDITION' : 'DETECTED DISEASE', style: AppTypography.poppins(size: 11, weight: FontWeight.w600, color: AppColors.gray600, letterSpacing: 0.6)),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(result.name, style: AppTypography.display(26))),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${result.conf.toStringAsFixed(1)}%', style: AppTypography.poppins(size: 26, weight: FontWeight.w800, color: result.accent)),
                          Text('confidence', style: AppTypography.mono(size: 10)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ConfidenceBar(value: result.conf, color: result.accent),
                ],
              ),
            ),
            if (mode == 'fruit') ...[const SizedBox(height: 14), FruitGradeCard(grade: result.grade ?? 'A')],
            const SizedBox(height: 14),
            SagingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [const IconSparkle(), const SizedBox(width: 10), Text('Recommendation', style: AppTypography.section(14))]),
                  const SizedBox(height: 10),
                  Text(result.rec, style: AppTypography.body(13.5, color: AppColors.inkSoft, height: 1.6)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: MetaRow(label: mode == 'fruit' ? 'Affected zone' : 'Affected part', value: result.part)),
                const SizedBox(width: 10),
                Expanded(child: MetaRow(label: mode == 'fruit' ? 'Grade' : 'Severity', value: result.severity, accent: result.accent)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: MetaRow(label: 'Model', value: 'MobileNetV2')),
                const SizedBox(width: 10),
                const Expanded(child: MetaRow(label: 'Scanned', value: 'Today, 9:41 AM')),
              ],
            ),
            const SizedBox(height: 14),
            if (scan != null) _ProbabilityCard(mode: mode, scan: scan),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    onPressed: () => app.go('capture', {'mode': mode}),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [IconCamera(), SizedBox(width: 8), Text('New scan')]),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    onPressed: () => app.go('dashboard'),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Done'), SizedBox(width: 8), IconCheck(color: Colors.white)]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ProbabilityCard extends StatelessWidget {
  const _ProbabilityCard({required this.mode, required this.scan});
  final String mode;
  final ScanInferenceResult scan;

  @override
  Widget build(BuildContext context) {
    final items = _probabilitiesFromScan(mode, scan);
    return SagingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('All probabilities', style: AppTypography.section(14)),
          const SizedBox(height: 12),
          ...items.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(e.$1, style: AppTypography.poppins(size: 12, weight: FontWeight.w600, color: AppColors.inkSoft)),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: LinearProgressIndicator(
                          value: e.$2 / 100,
                          minHeight: 6,
                          backgroundColor: AppColors.gray100,
                          color: e.$3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${e.$2.toStringAsFixed(2)}%',
                        textAlign: TextAlign.right,
                        style: AppTypography.mono(size: 11),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  List<(String, double, Color)> _probabilitiesFromScan(String mode, ScanInferenceResult scan) {
    const leafKeys = ['healthy', 'black_sigatoka', 'panama_wilt', 'anthracnose'];
    const fruitKeys = ['healthy', 'fruit_scarring'];
    final keys = mode == 'fruit' ? fruitKeys : leafKeys;
    final entries = keys
        .map((k) {
          final pct = (scan.allScores[k] ?? 0) * 100;
          final isTop = k == scan.labelKey;
          final color = isTop ? ScanResultMapper.toDiseaseView(scan).accent : AppColors.gray400;
          final label = k
              .split('_')
              .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
              .join(' ');
          return (label, pct, color);
        })
        .toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return entries;
  }
}

DiseaseResultView _diseaseFallback(String mode) {
  if (mode == 'fruit') {
    return DiseaseResultView(
      name: 'No Visible Defects',
      conf: 95.4,
      severity: 'Class A',
      part: 'Cavendish fruit — surface clean',
      rec: 'Premium export grade.',
      accent: AppColors.gEmerald,
      grade: 'A',
    );
  }
  return DiseaseResultView(
    name: 'Healthy',
    conf: 97.2,
    severity: 'Safe',
    part: 'Banana leaf, no symptoms',
    rec: 'No action needed. Continue routine monitoring.',
    accent: AppColors.gEmerald,
  );
}

class MetaRow extends StatelessWidget {
  const MetaRow({super.key, required this.label, required this.value, this.accent});
  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x0A14532D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppTypography.poppins(size: 10, weight: FontWeight.w600, color: AppColors.gray600, letterSpacing: 0.6)),
          const SizedBox(height: 3),
          Text(value, style: AppTypography.poppins(size: 13, weight: FontWeight.w700, color: accent ?? AppColors.ink, height: 1.3)),
        ],
      ),
    );
  }
}

class _GradeProfile {
  const _GradeProfile({
    required this.title,
    required this.tag,
    required this.accent,
    required this.cardBg,
    required this.tileBg,
    required this.border,
    required this.desc,
    required this.score,
    required this.marketability,
  });
  final String title, tag, desc, score, marketability;
  final Color accent, cardBg, tileBg, border;
}

const _gradeProfiles = <String, _GradeProfile>{
  'A': _GradeProfile(
    title: 'Class A · Premium', tag: 'EXPORT GRADE', marketability: 'Export-ready', score: '95–100',
    desc: 'Uniform color, no visible defects, ideal size. Suitable for premium export markets.',
    accent: Color(0xFF0EAD69), cardBg: Color(0x0A0EAD69), tileBg: Color(0x140EAD69), border: Color(0x400EAD69),
  ),
  'B': _GradeProfile(
    title: 'Class B · Standard', tag: 'LOCAL MARKET', marketability: 'Local fresh', score: '70–94',
    desc: 'Minor surface defects, slight color variance. Suitable for local supermarkets and wet markets.',
    accent: Color(0xFFF39C12), cardBg: Color(0x0AF39C12), tileBg: Color(0x14F39C12), border: Color(0x4DF39C12),
  ),
  'C': _GradeProfile(
    title: 'Class C · Processing', tag: 'PROCESSING ONLY', marketability: 'Processing', score: '0–69',
    desc: 'Heavy defects or rot. Not fit for fresh sale. Use for banana chips, vinegar, or compost.',
    accent: Color(0xFFE74C3C), cardBg: Color(0x0AE74C3C), tileBg: Color(0x14E74C3C), border: Color(0x4DE74C3C),
  ),
};

class FruitGradeCard extends StatelessWidget {
  const FruitGradeCard({super.key, required this.grade});
  final String grade;

  @override
  Widget build(BuildContext context) {
    final cur = _gradeProfiles[grade] ?? _gradeProfiles['A']!;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cur.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cur.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: cur.tileBg, borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.star_rounded, size: 18, color: cur.accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cavendish Quality Grade', style: AppTypography.section(14)),
                    const SizedBox(height: 1),
                    Text('PNS·BAFS 31 reference', style: AppTypography.mono(size: 11, color: AppColors.gray600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: ['A', 'B', 'C'].map((g) {
              final p = _gradeProfiles[g]!;
              final isCur = g == grade;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: g != 'C' ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isCur ? p.tileBg : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isCur ? p.accent : AppColors.gray200, width: isCur ? 1.5 : 1),
                  ),
                  child: Column(
                    children: [
                      Text(g, style: AppTypography.poppins(size: 18, weight: FontWeight.w800, color: isCur ? p.accent : AppColors.gray400)),
                      Text(g == 'A' ? 'PREMIUM' : g == 'B' ? 'STANDARD' : 'REJECT',
                          style: AppTypography.poppins(size: 9.5, weight: FontWeight.w700, color: isCur ? p.accent : AppColors.gray400)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cur.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(cur.title, style: AppTypography.section(13, color: cur.accent))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: cur.tileBg, borderRadius: BorderRadius.circular(100)),
                      child: Text(cur.tag, style: AppTypography.mono(size: 10, color: cur.accent)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(cur.desc, style: AppTypography.body(12.5, color: AppColors.inkSoft, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0x0A14532D)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DEFECT SCORE', style: AppTypography.poppins(size: 9.5, weight: FontWeight.w600, color: AppColors.gray600, letterSpacing: 0.4)),
                      const SizedBox(height: 2),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(text: cur.score, style: AppTypography.poppins(size: 14, weight: FontWeight.w800, color: cur.accent)),
                            TextSpan(text: ' / 100', style: AppTypography.poppins(size: 11, weight: FontWeight.w600, color: AppColors.gray400)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0x0A14532D)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MARKETABILITY', style: AppTypography.poppins(size: 9.5, weight: FontWeight.w600, color: AppColors.gray600, letterSpacing: 0.4)),
                      const SizedBox(height: 2),
                      Text(cur.marketability, style: AppTypography.poppins(size: 13, weight: FontWeight.w800, color: cur.accent)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ResultRipenessScreen extends StatefulWidget {
  const ResultRipenessScreen({super.key});

  @override
  State<ResultRipenessScreen> createState() => _ResultRipenessScreenState();
}

class _ResultRipenessScreenState extends State<ResultRipenessScreen> {
  bool saved = false;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final scan = app.lastScan;
    final imagePath = app.lastScanImagePath;
    final stage = scan?.labelKey ?? 'ripe';
    final tips = _ripenessProfile(stage);
    final ml = scan != null ? ScanResultMapper.toRipenessView(scan) : null;
    final label = ml?.label ?? tips.label;
    final conf = ml?.conf ?? tips.conf;
    final accent = ml?.accent ?? tips.color;

    if (!saved && scan != null) {
      saved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        app.addHistory(
          ScanHistoryItem(
            kind: 'ripeness',
            label: label,
            confidence: conf,
            severity: ScanResultMapper.historySeverity(scan),
            stage: stage,
            scanMode: 'ripeness',
            when: 'Just now',
            accent: ScanResultMapper.historyAccent(scan),
          ),
          imagePath: imagePath,
        );
      });
    }

    return ScreenScaffold(
      background: AppColors.cream,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          children: [
            Row(
              children: [
                BackButtonCircle(onTap: () => app.go('dashboard')),
                Expanded(child: Text('Ripeness Result', style: AppTypography.section(15), textAlign: TextAlign.center)),
                const SizedBox(width: 42),
              ],
            ),
            const SizedBox(height: 16),
            Stack(
              children: [
                SizedBox(
                  width: 240,
                  height: 240,
                  child: imagePath != null && File(imagePath).existsSync()
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(File(imagePath), width: 240, height: 240, fit: BoxFit.cover),
                        )
                      : BananaShot(stage: stage, size: 240),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(14)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('RIPENESS', style: AppTypography.poppins(size: 10, weight: FontWeight.w600, color: Colors.white70)),
                            Text(label, style: AppTypography.poppins(size: 18, weight: FontWeight.w800, color: Colors.white)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(14)),
                        child: Column(
                          children: [
                            Text('CONF', style: AppTypography.mono(size: 10, color: AppColors.gDark.withValues(alpha: 0.7))),
                            Text('${conf.toStringAsFixed(1)}%', style: AppTypography.poppins(size: 18, weight: FontWeight.w800, color: AppColors.gDark)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SagingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ripeness scale', style: AppTypography.section(14)),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: ['unripe', 'partial', 'ripe', 'overripe', 'rotten'].map((s) {
                      final isCur = s == stage;
                      return Expanded(
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                border: isCur ? Border.all(color: AppColors.yBanana, width: 2) : null,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: BananaShot(stage: s, size: 38),
                            ),
                            const SizedBox(height: 6),
                            Text(s, style: AppTypography.poppins(size: 9, weight: FontWeight.w700, color: isCur ? AppColors.ink : AppColors.gray400)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(tips.desc, style: AppTypography.poppins(size: 12.5, color: AppColors.gray600, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _TipCard(title: 'Best use', icon: const IconHeart(), text: ml?.rec ?? tips.use, gradient: LinearGradient(colors: [AppColors.yPrimary.withValues(alpha: 0.12), Colors.white])),
            const SizedBox(height: 10),
            _TipCard(title: 'Storage tip', icon: const IconShield(), text: tips.store, gradient: LinearGradient(colors: [AppColors.gLeaf.withValues(alpha: 0.08), Colors.white])),
            const SizedBox(height: 14),
            NutritionInsight(stage: stage),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: MetaRow(label: 'Variety guess', value: 'Cavendish')),
                const SizedBox(width: 10),
                Expanded(child: MetaRow(label: 'Sugar est.', value: stage == 'ripe' ? 'High' : stage == 'unripe' ? 'Low' : 'Medium')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: MetaRow(label: 'Model', value: 'EfficientNetB0')),
                const SizedBox(width: 10),
                Expanded(child: MetaRow(label: 'Scanned', value: 'Today, 9:41 AM')),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    onPressed: () => app.go('capture', {'mode': 'ripeness'}),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [IconCamera(), SizedBox(width: 8), Text('New scan')],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    onPressed: () => app.go('dashboard'),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [Text('Done'), SizedBox(width: 8), IconCheck(color: Colors.white)],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RipenessProfile {
  _RipenessProfile({required this.label, required this.conf, required this.color, required this.use, required this.store, required this.desc});
  final String label;
  final double conf;
  final Color color;
  final String use;
  final String store;
  final String desc;
}

_RipenessProfile _ripenessProfile(String src) {
  final map = <String, _RipenessProfile>{
    'unripe': _RipenessProfile(label: 'Unripe', conf: 94.10, color: const Color(0xFF7CB342), use: 'Best for cooking, frying, or boiling', store: 'Keep at room temperature; will ripen in 3–5 days', desc: 'Skin is green, firm, and starchy.'),
    'partial': _RipenessProfile(label: 'Partially Ripe', conf: 91.65, color: const Color(0xFFC5D940), use: 'Eat in 1–2 days for ideal sweetness', store: 'Counter-store; check daily', desc: 'Yellow with green tips.'),
    'ripe': _RipenessProfile(label: 'Ripe', conf: 96.80, color: AppColors.yPrimary, use: 'Ready for eating or selling', store: 'Consume or sell soon for best quality', desc: 'Fully yellow with minimal spotting.'),
    'overripe': _RipenessProfile(label: 'Overripe', conf: 93.42, color: const Color(0xFFA37200), use: 'Best for baking — banana bread, smoothies', store: 'Refrigerate or freeze for later use', desc: 'Heavily spotted; very sweet but soft.'),
    'rotten': _RipenessProfile(label: 'Rotten', conf: 97.55, color: const Color(0xFF5C3A0E), use: 'Not safe for consumption', store: 'Discard or compost', desc: 'Skin is mostly brown/black.'),
  };
  return map[src] ?? map['ripe']!;
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.title, required this.icon, required this.text, required this.gradient});
  final String title;
  final Widget icon;
  final String text;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return SagingCard(
      gradient: gradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [icon, const SizedBox(width: 10), Text(title, style: AppTypography.section(14))]),
          const SizedBox(height: 8),
          Text(text, style: AppTypography.body(13.5, color: AppColors.inkSoft, height: 1.55)),
        ],
      ),
    );
  }
}

class _NutritionProfile {
  const _NutritionProfile({
    required this.bullets,
    required this.showChips,
    required this.accent,
    required this.gradStart,
    required this.gradEnd,
    required this.border,
  });
  final List<String> bullets;
  final bool showChips;
  final Color accent, gradStart, gradEnd, border;
}

const _nutritionProfiles = <String, _NutritionProfile>{
  'unripe': _NutritionProfile(
    bullets: ['Less sweet', 'Higher resistant starch', 'Best for cooking or storing longer'],
    showChips: true, accent: Color(0xFF7CB342),
    gradStart: Color(0x1A7CB342), gradEnd: Color(0x0DF7C948), border: Color(0x407CB342),
  ),
  'partial': _NutritionProfile(
    bullets: ['Balanced firmness and sweetness', 'Good for short-term storage or selling soon'],
    showChips: true, accent: Color(0xFFA37200),
    gradStart: Color(0x1FF7C948), gradEnd: Color(0x0D2ECC71), border: Color(0x4DF7C948),
  ),
  'ripe': _NutritionProfile(
    bullets: ['Naturally sweeter at this stage', 'Good for quick energy, snacks, smoothies, or selling'],
    showChips: true, accent: Color(0xFF0EAD69),
    gradStart: Color(0x1AF7C948), gradEnd: Color(0x122ECC71), border: Color(0x4DF7C948),
  ),
  'overripe': _NutritionProfile(
    bullets: ['Very sweet and soft', 'Best for baking, smoothies, or processing'],
    showChips: true, accent: Color(0xFFA37200),
    gradStart: Color(0x14A37200), gradEnd: Color(0x0FF7C948), border: Color(0x40A37200),
  ),
  'rotten': _NutritionProfile(
    bullets: ['Not recommended for consumption', 'Discard properly'],
    showChips: false, accent: Color(0xFFE74C3C),
    gradStart: Color(0x0FE74C3C), gradEnd: Color(0xFFFFFFFF), border: Color(0x40E74C3C),
  ),
};

const _nutrientChips = <(String, String, Color, Color, String)>[
  ('Energy',        '89 kcal', Color(0x33F7C948), Color(0xFFA37200), '⚡'),
  ('Carbohydrates', '22.8 g',  Color(0x38FFD166), Color(0xFF7C4A0A), '◆'),
  ('Fiber',         '2.6 g',   Color(0x262ECC71), Color(0xFF0EAD69), '❋'),
  ('Potassium',     '358 mg',  Color(0x210EAD69), Color(0xFF0E8B57), '★'),
];

class NutritionInsight extends StatelessWidget {
  const NutritionInsight({super.key, required this.stage});
  final String stage;

  @override
  Widget build(BuildContext context) {
    final p = _nutritionProfiles[stage] ?? _nutritionProfiles['ripe']!;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.gradStart, p.gradEnd],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0x262ECC71),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: CustomPaint(
                    size: const Size(18, 18),
                    painter: _LeafEnergyPainter(color: const Color(0xFF0EAD69)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nutrition Insight', style: AppTypography.section(14)),
                    const SizedBox(height: 1),
                    Text('Based on a 100 g raw banana reference',
                        style: AppTypography.poppins(size: 11, weight: FontWeight.w400, color: AppColors.gray600)),
                  ],
                ),
              ),
            ],
          ),
          if (p.showChips) ...[
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.4,
              children: _nutrientChips
                  .map((c) => _NutrientChip(c.$1, c.$2, c.$3, c.$4, c.$5))
                  .toList(),
            ),
            const SizedBox(height: 12),
          ] else
            const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: p.showChips ? const Color(0xB3FFFFFF) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.showChips ? const Color(0xCCFFFFFF) : p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: p.bullets.asMap().entries.map((e) {
                final isLast = e.key == p.bullets.length - 1;
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.value,
                          style: AppTypography.body(12.5, color: AppColors.inkSoft, height: 1.5).copyWith(
                            fontWeight: stage == 'rotten' ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Values may vary depending on banana size, variety, and ripeness stage.',
            style: AppTypography.body(10.5, color: AppColors.gray600, height: 1.45, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

class _NutrientChip extends StatelessWidget {
  const _NutrientChip(this.label, this.value, this.iconBg, this.iconColor, this.glyph);
  final String label, value, glyph;
  final Color iconBg, iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x0D14532D)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(9)),
            child: Center(
              child: Text(glyph, style: TextStyle(color: iconColor, fontSize: 14, fontWeight: FontWeight.w800, height: 1)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label.toUpperCase(),
                    style: AppTypography.poppins(size: 10, weight: FontWeight.w600, color: AppColors.gray600, letterSpacing: 0.4)),
                Text(value, style: AppTypography.poppins(size: 13.5, weight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LeafEnergyPainter extends CustomPainter {
  const _LeafEnergyPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(
      Path()
        ..moveTo(20 * s, 4 * s)
        ..relativeCubicTo(-9 * s, 0, -15 * s, 5 * s, -15 * s, 13 * s)
        ..relativeCubicTo(0, 2 * s, .4 * s, 4 * s, 1 * s, 5 * s)
        ..relativeCubicTo(5 * s, -1 * s, 13 * s, -3 * s, 14 * s, -12 * s),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(5 * s, 22 * s)
        ..relativeCubicTo(3 * s, -7 * s, 7 * s, -11 * s, 14 * s, -13 * s),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(12 * s, 8 * s)
        ..relativeLineTo(-2 * s, 4 * s)
        ..relativeLineTo(3 * s, 0)
        ..relativeLineTo(-2 * s, 4 * s),
      paint,
    );
  }

  @override
  bool shouldRepaint(_LeafEnergyPainter old) => old.color != color;
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String filter = 'All';
  final filters = ['All', 'Disease', 'Ripeness', 'High Risk', 'Healthy'];

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final filtered = app.history.where((h) {
      if (filter == 'All') return true;
      if (filter == 'Disease') return h.kind == 'disease';
      if (filter == 'Ripeness') return h.kind == 'ripeness';
      if (filter == 'High Risk') return h.severity == 'High';
      if (filter == 'Healthy') return h.label == 'Healthy';
      return true;
    }).toList();

    return ScreenScaffold(
      background: AppColors.cream,
      bottomNav: BottomNav(tab: app.tab, onTab: app.onTab),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('History', style: AppTypography.display(28)),
                Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: AppColors.gray200)),
                  child: const SizedBox(width: 42, height: 42, child: IconFilter()),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: filters.map((f) {
                final sel = filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f),
                    selected: sel,
                    onSelected: (_) => setState(() => filter = f),
                    labelStyle: AppTypography.poppins(size: 12.5, weight: FontWeight.w600, color: sel ? Colors.white : AppColors.ink),
                    selectedColor: AppColors.gEmerald,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: sel ? Colors.transparent : AppColors.gray200),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 120),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final h = filtered[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      onTap: () => app.go(
                        h.kind == 'disease' ? 'result-disease' : 'result-ripeness',
                        {'src': h.stage, 'mode': h.captureMode},
                      ),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ScanHistoryThumbnail(item: h, size: 64),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Pill(label: h.kind == 'disease' ? 'Disease' : 'Ripeness', color: h.kind == 'disease' ? AppColors.gDark : const Color(0xFF7C4A0A)),
                                  const SizedBox(height: 4),
                                  Text(h.label, style: AppTypography.poppins(size: 14, weight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                                  Text('${h.confidence}% • ${h.when}', style: AppTypography.mono(size: 11)),
                                ],
                              ),
                            ),
                            const IconChev(color: AppColors.gray400),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class BananaInfoScreen extends StatefulWidget {
  const BananaInfoScreen({super.key});

  @override
  State<BananaInfoScreen> createState() => _BananaInfoScreenState();
}

class _BananaInfoScreenState extends State<BananaInfoScreen> {
  int open = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final sections = [
      ('Common banana diseases', const LeafIcon(), AppColors.gLeaf.withValues(alpha: 0.12), [
        ('Black Sigatoka', 'A fungal disease causing dark streaks on leaves.'),
        ('Panama Wilt', 'A soil-borne fungus that yellows leaves.'),
      ]),
      ('Ripeness stages', const BananaIcon(), AppColors.yPrimary.withValues(alpha: 0.18), [
        ('Unripe', 'Green, firm, starchy.'),
        ('Ripe', 'Fully yellow, peak flavor.'),
      ]),
      ('Storage & handling', const IconShield(), AppColors.gEmerald.withValues(alpha: 0.12), [
        ('Counter-store unripe bananas', 'Keep at 15–20°C.'),
      ]),
    ];

    return ScreenScaffold(
      background: AppColors.cream,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Row(
              children: [
                BackButtonCircle(onTap: () => app.go('dashboard')),
                const SizedBox(width: 12),
                Text('Banana Info', style: AppTypography.title(20)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: sections.length,
              itemBuilder: (context, i) {
                final s = sections[i];
                final expanded = open == i;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SagingCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(color: s.$3, borderRadius: BorderRadius.circular(12)),
                            child: Center(child: s.$2),
                          ),
                          title: Text(s.$1, style: AppTypography.section(14)),
                          subtitle: Text('${s.$4.length} topics', style: AppTypography.body(11.5)),
                          trailing: AnimatedRotation(turns: expanded ? 0.25 : 0, duration: const Duration(milliseconds: 250), child: const IconChev(color: AppColors.gray400)),
                          onTap: () => setState(() => open = expanded ? -1 : i),
                        ),
                        if (expanded)
                          ...s.$4.map((it) => Padding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(it.$1, style: AppTypography.poppins(size: 13.5, weight: FontWeight.w700)),
                                    Text(it.$2, style: AppTypography.body(12.5)),
                                  ],
                                ),
                              )),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
