import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/scan_validation.dart';
import '../services/scan_service.dart';
import 'scan_crop_screen.dart';
import '../widgets/scan_camera_view.dart';
import '../widgets/scan_image_preview.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../icons/saging_icons.dart';
import '../widgets/banana_shot.dart';
import '../widgets/scan_history_thumbnail.dart';
import '../widgets/saging_widgets.dart';
import '../widgets/user_avatar.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final history = app.history;
    final healthy = history.where((h) => h.kind == 'disease' && h.label == 'Healthy').length;
    final risk = history.where((h) => h.severity == 'High').length;
    final ripeCount = history.where((h) => h.kind == 'ripeness' && h.label == 'Ripe').length;

    return ScreenScaffold(
      background: AppColors.cream,
      bottomNav: BottomNav(tab: app.tab, onTab: app.onTab),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      UserAvatar(user: app.user, size: 46, radius: 14, fontSize: 18),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Good morning', style: AppTypography.poppins(size: 12, color: AppColors.gray600)),
                          Text(app.user.displayFirst, style: AppTypography.section(17)),
                        ],
                      ),
                    ],
                  ),
                  Stack(
                    children: [
                      Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: AppColors.gray200),
                        ),
                        child: const SizedBox(width: 42, height: 42, child: IconBell()),
                      ),
                      Positioned(
                        top: 9,
                        right: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What would you like\nto scan today?', style: AppTypography.display(26)),
                  const SizedBox(height: 4),
                  Text('Two AI models. One tap away.', style: AppTypography.body(14)),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      Pill(label: 'Offline AI ready', color: AppColors.gDark, bg: Color(0x262ECC71), icon: IconWifiOff(size: 11)),
                      Pill(label: 'Models v2.1', color: Color(0xFFA37200), bg: Color(0x33F7C948), icon: IconSparkle(size: 11)),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                children: [
                  _FeatureCard(
                    gradient: const LinearGradient(colors: [AppColors.gEmerald, AppColors.gDark]),
                    title: 'Disease Detection',
                    subtitle: 'Two models. Leaf disease detection and fruit defect grading.',
                    icon: const LeafIcon(size: 24, color: Colors.white),
                    onTap: () => app.go('scan-mode', {'preset': 'leaf'}),
                  ),
                  const SizedBox(height: 14),
                  _FeatureCard(
                    gradient: const LinearGradient(colors: [AppColors.yBanana, AppColors.yPrimary]),
                    title: 'Ripeness Classification',
                    subtitle: 'Know if a banana is unripe, ripe, or overripe. Get storage and sell-by tips.',
                    icon: const BananaIcon(size: 24, color: AppColors.gDark),
                    darkText: true,
                    onTap: () => app.go('scan-mode', {'preset': 'ripeness'}),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Your activity', style: AppTypography.section(16)),
                      TextButton(onPressed: () => app.onTab('history'), child: const Text('View all')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.35,
                    children: [
                      StatCard(value: '${history.length}', label: 'Total scans', icon: const IconStat()),
                      StatCard(value: '$healthy', label: 'Healthy results', icon: const IconHeart(), accent: AppColors.gEmerald, bg: AppColors.gEmerald.withValues(alpha: 0.1)),
                      StatCard(value: '$risk', label: 'High risk found', icon: const IconAlert(), accent: AppColors.red, bg: AppColors.red.withValues(alpha: 0.1)),
                      StatCard(value: ripeCount > 0 ? 'Ripe' : '—', label: 'Most common ripeness', icon: const BananaIcon(size: 18), accent: const Color(0xFFA37200), bg: AppColors.yPrimary.withValues(alpha: 0.18)),
                    ],
                  ),
                ],
              ),
            ),
            if (history.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Recent scan', style: AppTypography.section(16)),
                    const SizedBox(height: 12),
                    SagingCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ScanHistoryThumbnail(item: history.first, size: 64),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Pill(
                                  label: history.first.kind == 'disease' ? 'Disease' : 'Ripeness',
                                  color: history.first.kind == 'disease' ? AppColors.gDark : const Color(0xFF7C4A0A),
                                  bg: history.first.kind == 'disease' ? const Color(0x262ECC71) : const Color(0x33F7C948),
                                ),
                                const SizedBox(height: 4),
                                Text(history.first.label, style: AppTypography.poppins(size: 14, weight: FontWeight.w700)),
                                Text('${history.first.confidence}% • ${history.first.when}', style: AppTypography.mono(size: 11)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.darkText = false,
  });

  final Gradient gradient;
  final String title;
  final String subtitle;
  final Widget icon;
  final VoidCallback onTap;
  final bool darkText;

  @override
  Widget build(BuildContext context) {
    final fg = darkText ? AppColors.gDark : Colors.white;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: (darkText ? AppColors.yPrimary : AppColors.gDark).withValues(alpha: 0.45),
                blurRadius: 36,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: (darkText ? AppColors.gDark : Colors.white).withValues(alpha: darkText ? 0.15 : 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(child: icon),
              ),
              const SizedBox(height: 14),
              Text(title, style: AppTypography.title(20, color: fg)),
              const SizedBox(height: 6),
              Text(subtitle, style: AppTypography.poppins(size: 13, color: fg.withValues(alpha: 0.85), height: 1.5)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: darkText ? AppColors.gDark : AppColors.yBanana,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Scan Now', style: AppTypography.poppins(size: 12, weight: FontWeight.w700, color: darkText ? AppColors.yBanana : AppColors.gDark)),
                    IconChev(size: 14, color: darkText ? AppColors.yBanana : AppColors.gDark),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScanModeScreen extends StatefulWidget {
  const ScanModeScreen({super.key});

  @override
  State<ScanModeScreen> createState() => _ScanModeScreenState();
}

class _ScanModeScreenState extends State<ScanModeScreen> {
  late String mode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final preset = context.read<AppState>().params['preset'] as String? ?? 'leaf';
    mode = preset == 'disease' ? 'leaf' : preset;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return ScreenScaffold(
      background: AppColors.cream,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Row(
              children: [
                BackButtonCircle(onTap: () => app.go('dashboard')),
                const SizedBox(width: 12),
                Text('Choose scan mode', style: AppTypography.title(20)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              children: [
                Text('Pick the right model for what you\'re scanning. You can switch anytime.', style: AppTypography.body(14)),
                const SizedBox(height: 16),
                _ModeTile(
                  id: 'leaf',
                  title: 'Disease Detection',
                  desc: 'For banana leaves, fruits, or plant parts. Detects fungal & bacterial diseases.',
                  chips: const ['Sigatoka', 'Panama Wilt', 'Anthracnose', 'Healthy', 'Fruit Scarring'],
                  selected: mode == 'leaf',
                  onTap: () => setState(() => mode = 'leaf'),
                ),
                const SizedBox(height: 10),
                _ModeTile(id: 'fruit', title: 'Fruit Defect Detection', desc: 'For banana fruits only. Grades quality and finds bruises, scars, or rot.', chips: const ['Class A', 'Class B', 'Class C', 'Reject'], selected: mode == 'fruit', onTap: () => setState(() => mode = 'fruit'), mint: true),
                const SizedBox(height: 10),
                _ModeTile(id: 'ripeness', title: 'Ripeness Classification', desc: 'Use a clear photo of the banana fruit. Classifies the ripeness stage.', chips: const ['Unripe', 'Partial', 'Ripe', 'Overripe', 'Rotten'], selected: mode == 'ripeness', onTap: () => setState(() => mode = 'ripeness'), yellow: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: PrimaryButton(
              onPressed: () => app.go('capture', {'mode': mode}),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Continue'), SizedBox(width: 8), IconChev(size: 18, color: Colors.white)]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.id,
    required this.title,
    required this.desc,
    required this.chips,
    required this.selected,
    required this.onTap,
    this.yellow = false,
    this.mint = false,
  });
  final String id;
  final String title;
  final String desc;
  final List<String> chips;
  final bool selected;
  final VoidCallback onTap;
  final bool yellow;
  final bool mint;

  Color get _border => yellow ? AppColors.yPrimary : (mint ? const Color(0xFF0E8B57) : AppColors.gEmerald);
  Color get _chipBg => yellow
      ? AppColors.yPrimary.withValues(alpha: 0.18)
      : (mint ? AppColors.gEmerald.withValues(alpha: 0.1) : AppColors.gDark.withValues(alpha: 0.07));
  Color get _chipColor => yellow
      ? const Color(0xFF7C4A0A)
      : (mint ? const Color(0xFF0E8B57) : AppColors.gDark);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? (yellow
              ? AppColors.yPrimary.withValues(alpha: 0.16)
              : (mint ? AppColors.gEmerald.withValues(alpha: 0.12) : AppColors.gLeaf.withValues(alpha: 0.12)))
          : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: selected ? _border : AppColors.gray200, width: selected ? 2 : 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: yellow
                      ? const LinearGradient(colors: [AppColors.yBanana, AppColors.yPrimary])
                      : (mint
                          ? const LinearGradient(colors: [AppColors.gEmerald, Color(0xFF0E8B57)])
                          : const LinearGradient(colors: [AppColors.gLeaf, AppColors.gDark])),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: id == 'leaf'
                      ? const LeafIcon(size: 26, color: Colors.white)
                      : BananaIcon(size: 26, color: yellow ? AppColors.gDark : Colors.white),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(title, style: AppTypography.title(15))),
                        if (selected)
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(color: _border, shape: BoxShape.circle),
                            child: IconCheck(size: 12, color: yellow ? AppColors.gDark : Colors.white),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(desc, style: AppTypography.body(12.5, height: 1.45)),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: chips
                          .map((c) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                decoration: BoxDecoration(color: _chipBg, borderRadius: BorderRadius.circular(100)),
                                child: Text(c, style: AppTypography.poppins(size: 10, weight: FontWeight.w600, color: _chipColor)),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  final _picker = ImagePicker();
  final _cameraKey = GlobalKey<ScanCameraViewState>();
  bool preview = false;
  bool _busy = false;
  String? imagePath;

  Future<void> _captureFromPreview() async {
    final camera = _cameraKey.currentState;
    if (camera == null || !camera.isReady || _busy) return;
    setState(() => _busy = true);
    try {
      final prepared = await camera.takePreparedPhoto();
      if (prepared == null || !mounted) return;
      if (!mounted) return;
      setState(() {
        imagePath = prepared;
        preview = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Capture failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickFromGallery() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 95);
      if (file == null || !mounted) return;
      setState(() => _busy = false);

      final prepared = await ScanImageCropScreen.open(context, file.path);
      if (prepared == null || !mounted) return;
      setState(() {
        imagePath = prepared;
        preview = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load image: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _retake() {
    setState(() {
      preview = false;
      imagePath = null;
    });
  }

  void _analyze() {
    final app = context.read<AppState>();
    final mode = app.params['mode'] as String? ?? 'leaf';
    if (imagePath == null) return;
    app.go('analyzing', {'mode': mode, 'imagePath': imagePath});
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final mode = app.params['mode'] as String? ?? 'leaf';

    return ScreenScaffold(
      background: AppColors.captureBg,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Material(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: Colors.white.withValues(alpha: 0.12))),
                  child: InkWell(
                    onTap: () => app.go('scan-mode', {'preset': mode}),
                    borderRadius: BorderRadius.circular(14),
                    child: const SizedBox(width: 42, height: 42, child: IconClose(color: Colors.white)),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(100)),
                  child: Row(
                    children: [
                      mode == 'leaf' ? const LeafIcon(size: 14) : const BananaIcon(size: 14),
                      const SizedBox(width: 6),
                      Text(mode == 'leaf' ? 'Leaf disease' : mode == 'fruit' ? 'Fruit defect' : 'Ripeness scan', style: AppTypography.poppins(size: 12, weight: FontWeight.w600, color: Colors.white)),
                    ],
                  ),
                ),
                const SizedBox(width: 42),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: preview && imagePath != null
                  ? ScanImagePreview(imagePath: imagePath!)
                  : ScanCameraView(key: _cameraKey),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: preview
                ? Column(
                    children: [
                      SecondaryButton(
                        onPressed: _busy ? null : _retake,
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [IconCamera(), SizedBox(width: 8), Text('Retake')]),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        onPressed: _busy || imagePath == null ? null : _analyze,
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [IconSparkle(color: Colors.white), SizedBox(width: 8), Text('Analyze image')]),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _CamAction(
                        label: 'Upload & crop',
                        icon: const IconGallery(color: Colors.white),
                        onTap: _busy ? null : _pickFromGallery,
                      ),
                      GestureDetector(
                        onTap: _busy ? null : _captureFromPreview,
                        child: Container(
                          width: 78,
                          height: 78,
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Color(0x99FFD166), blurRadius: 36, offset: Offset(0, 18))],
                          ),
                          child: Container(
                            decoration: const BoxDecoration(gradient: AppColors.gradButton, shape: BoxShape.circle),
                            child: _busy
                                ? const Padding(padding: EdgeInsets.all(22), child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const IconCamera(size: 28, color: Colors.white),
                          ),
                        ),
                      ),
                      const _CamAction(label: '224×224', icon: Icon(Icons.crop_square, color: Colors.white70, size: 22)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _CamAction extends StatelessWidget {
  const _CamAction({required this.label, required this.icon, this.onTap});
  final String label;
  final Widget icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
            ),
            child: Center(child: icon),
          ),
          const SizedBox(height: 6),
          Text(label, style: AppTypography.poppins(size: 11, weight: FontWeight.w600, color: Colors.white)),
        ],
      ),
    );
  }
}

class QualityWarnScreen extends StatelessWidget {
  const QualityWarnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final mode = app.params['mode'] as String? ?? 'leaf';
    final imagePath = app.params['imagePath'] as String?;
    final reason = app.params['reason'] as String? ?? 'blur';
    final title = app.params['title'] as String? ?? 'Please retake the photo';
    final message = app.params['message'] as String? ??
        'Use a sharp, well-lit photo with the subject inside the square frame.';
    final metrics = app.params['metrics'] as Map<String, dynamic>? ?? {};

    final isWrongSubject = reason == 'wrong_subject';
    final accent = isWrongSubject ? AppColors.red : AppColors.orange;

    return ScreenScaffold(
      background: AppColors.captureBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (imagePath != null && File(imagePath).existsSync())
            Opacity(
              opacity: 0.35,
              child: Image.file(File(imagePath), fit: BoxFit.cover, width: double.infinity, height: double.infinity),
            )
          else
            Opacity(opacity: 0.35, child: Center(child: BananaShot(stage: mode == 'leaf' ? 'leaf' : 'ripe', size: 280))),
          Container(
            color: Colors.black.withValues(alpha: 0.45),
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(color: accent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                    child: IconAlert(size: 32, color: accent),
                  ),
                  const SizedBox(height: 16),
                  Text(title, style: AppTypography.title(20), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(message, style: AppTypography.body(14), textAlign: TextAlign.center),
                  if (metrics.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        for (var i = 0; i < metrics.length && i < 3; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _Metric(
                              metrics.keys.elementAt(i),
                              metrics.values.elementAt(i).toString(),
                              metrics.keys.elementAt(i) == 'Subject' ? AppColors.red : AppColors.orange,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  PrimaryButton(
                    onPressed: () => app.go('capture', {'mode': mode}),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [IconCamera(color: Colors.white), SizedBox(width: 8), Text('Retake photo')],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.orange.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.orange.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            Text(label.toUpperCase(), style: AppTypography.poppins(size: 10, weight: FontWeight.w600, color: AppColors.gray600, letterSpacing: 0.5)),
            const SizedBox(height: 4),
            Text(value, style: AppTypography.poppins(size: 12, weight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}

class AnalyzingScreen extends StatefulWidget {
  const AnalyzingScreen({super.key});

  @override
  State<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen> {
  int step = 0;
  String? _error;
  final steps = const [
    'Pre-processing image',
    'Running detection model',
    'Cross-checking confidence',
    'Building recommendation',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runAnalysis());
  }

  Future<void> _runAnalysis() async {
    final app = context.read<AppState>();
    final scan = context.read<ScanService>();
    final mode = app.params['mode'] as String? ?? 'leaf';
    final imagePath = app.params['imagePath'] as String?;

    if (imagePath == null || !File(imagePath).existsSync()) {
      if (!mounted) return;
      setState(() => _error = 'No image to analyze. Please capture again.');
      return;
    }

    try {
      if (mounted) setState(() => step = 1);
      await scan.ensureForMode(mode);
      if (!mounted) return;
      if (scan.error != null) {
        setState(() => _error = scan.error);
        return;
      }

      if (mounted) setState(() => step = 2);
      final result = await scan.analyzeFile(mode: mode, imagePath: imagePath);

      if (mounted) setState(() => step = 3);
      await Future<void>.delayed(const Duration(milliseconds: 200));

      if (mounted) setState(() => step = 4);
      await Future<void>.delayed(const Duration(milliseconds: 150));

      if (!mounted) return;
      app.setScanResult(result, imagePath: imagePath);
      app.go(mode == 'ripeness' ? 'result-ripeness' : 'result-disease', {'mode': mode});
    } on ScanValidationFailure catch (e) {
      if (!mounted) return;
      app.go('quality-warn', {
        'mode': mode,
        'imagePath': imagePath,
        'reason': e.reason,
        'title': e.title,
        'message': e.message,
        'metrics': e.metrics,
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final imagePath = app.params['imagePath'] as String?;

    return ScreenScaffold(
      background: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradDark),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PulseRing(
                  size: 140,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: imagePath != null && File(imagePath).existsSync()
                          ? Image.file(File(imagePath), width: 140, height: 140, fit: BoxFit.cover)
                          : Center(child: BananaShot(stage: 'ripe', size: 120)),
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 20),
                  Text(_error!, style: AppTypography.body(13, color: Colors.white70), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    onPressed: () => app.go('capture', {'mode': app.params['mode']}),
                    child: const Text('Back to capture'),
                  ),
                ],
                const SizedBox(height: 36),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.yBanana.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: AppColors.yBanana.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const IconSparkle(size: 11, color: AppColors.yBanana),
                      const SizedBox(width: 6),
                      Text('AI ANALYZING', style: AppTypography.poppins(size: 11, weight: FontWeight.w700, color: AppColors.yBanana)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('Analyzing your banana', style: AppTypography.display(24, color: Colors.white), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('Running TFLite model on-device. No data leaves your phone.', style: AppTypography.poppins(size: 14, color: Colors.white.withValues(alpha: 0.75)), textAlign: TextAlign.center),
                const SizedBox(height: 28),
                ...List.generate(steps.length, (i) {
                  final done = i < step;
                  final active = i == step;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: active ? AppColors.yBanana.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: active ? AppColors.yBanana.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.07)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: done ? AppColors.yBanana : (active ? AppColors.yBanana.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.08)),
                            shape: BoxShape.circle,
                          ),
                          child: done
                              ? const IconCheck(size: 13, color: AppColors.gDark)
                              : (active ? const SizedBox(width: 12, height: 12, child: SpinLoader(size: 12, color: AppColors.yBanana)) : null),
                        ),
                        const SizedBox(width: 12),
                        Text(steps[i], style: AppTypography.poppins(size: 13, weight: FontWeight.w600, color: Colors.white.withValues(alpha: done || active ? 1 : 0.5))),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
