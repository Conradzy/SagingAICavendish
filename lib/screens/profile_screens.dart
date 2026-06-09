import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../services/auth_service.dart';
import '../core/models.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../icons/saging_icons.dart';
import '../widgets/saging_widgets.dart';
import '../widgets/user_avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.user;
    final history = app.history;

    return ScreenScaffold(
      background: AppColors.cream,
      bottomNav: BottomNav(tab: app.tab, onTab: app.onTab),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.yBanana.withValues(alpha: 0.25), Colors.transparent],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Profile', style: AppTypography.display(24)),
                      Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: AppColors.gray200)),
                        child: InkWell(
                          onTap: () => app.go('settings'),
                          borderRadius: BorderRadius.circular(14),
                          child: const SizedBox(width: 42, height: 42, child: IconCog()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          UserAvatar(user: user, size: 84, radius: 24, fontSize: 34),
                          Positioned(
                            right: -4,
                            bottom: -4,
                            child: Material(
                              color: Colors.white,
                              shape: const CircleBorder(side: BorderSide(color: AppColors.cream, width: 2)),
                              child: InkWell(
                                onTap: () => app.go('edit-profile'),
                                customBorder: const CircleBorder(),
                                child: const Padding(padding: EdgeInsets.all(6), child: IconEdit(size: 14, color: AppColors.gDark)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${user.first} ${user.last}', style: AppTypography.title(20)),
                            Text(user.email, style: AppTypography.body(13), overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(color: AppColors.gLeaf.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(100)),
                              child: Text('ACTIVE • FARMER PLAN', style: AppTypography.poppins(size: 10.5, weight: FontWeight.w700, color: AppColors.gEmerald, letterSpacing: 0.3)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
              child: SagingCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(child: _ProfileStat('${history.length}', 'Total scans')),
                    Expanded(child: _ProfileStat('${history.where((h) => h.kind == 'disease').length}', 'Disease scans', showSep: true)),
                    Expanded(child: _ProfileStat('${history.where((h) => h.kind == 'ripeness').length}', 'Ripeness scans', showSep: true)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle('Account'),
                  _MenuList(children: [
                    _MenuItem(icon: const IconEdit(), label: 'Edit profile', onTap: () => app.go('edit-profile')),
                    const _MenuItem(icon: IconLock(), label: 'Change password'),
                    const _MenuItem(icon: IconBell(), label: 'Notifications', rightLabel: 'On'),
                  ]),
                  _SectionTitle('App'),
                  _MenuList(children: [
                    _MenuItem(icon: const IconInfo(), label: 'Banana information', onTap: () => app.go('banana-info')),
                    const _MenuItem(icon: IconWifiOff(), label: 'Offline AI', rightLabel: 'Enabled', rightColor: AppColors.gEmerald),
                    _MenuItem(icon: const IconCog(), label: 'Settings', onTap: () => app.go('settings')),
                  ]),
                  _SectionTitle('About'),
                  _MenuList(children: const [
                    _MenuItem(icon: IconShield(), label: 'Privacy policy'),
                    _MenuItem(icon: IconHeart(), label: 'Rate SagingAI', rightLabel: 'v2.1.0'),
                  ]),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await context.read<AuthService>().signOut();
                      app.clearUserSession();
                      if (context.mounted) app.go('login');
                    },
                    icon: const IconLogout(color: AppColors.red),
                    label: Text('Log out', style: AppTypography.poppins(size: 14, weight: FontWeight.w700, color: AppColors.red)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      side: BorderSide(color: AppColors.red.withValues(alpha: 0.18)),
                      backgroundColor: AppColors.red.withValues(alpha: 0.08),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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

class _ProfileStat extends StatelessWidget {
  const _ProfileStat(this.n, this.l, {this.showSep = false});
  final String n;
  final String l;
  final bool showSep;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: showSep ? const BoxDecoration(border: Border(left: BorderSide(color: AppColors.gray100))) : null,
      child: Column(
        children: [
          Text(n, style: AppTypography.poppins(size: 22, weight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(l, style: AppTypography.poppins(size: 10.5, weight: FontWeight.w600, color: AppColors.gray600)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(text.toUpperCase(), style: AppTypography.poppins(size: 11, weight: FontWeight.w700, color: AppColors.gray600, letterSpacing: 0.7)),
    );
  }
}

class _MenuList extends StatelessWidget {
  const _MenuList({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SagingCard(padding: EdgeInsets.zero, child: Column(children: children));
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    this.onTap,
    this.rightLabel,
    this.rightColor,
    this.toggle,
    this.toggleOn,
    this.onToggle,
    this.danger = false,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onTap;
  final String? rightLabel;
  final Color? rightColor;
  final bool? toggle;
  final bool? toggleOn;
  final VoidCallback? onToggle;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: (danger ? AppColors.red : AppColors.gLeaf).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconTheme(data: IconThemeData(color: danger ? AppColors.red : AppColors.gEmerald, size: 18), child: icon),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: AppTypography.poppins(size: 14, weight: FontWeight.w600, color: danger ? AppColors.red : AppColors.ink))),
      if (toggle != null)
        SagingToggle(value: toggleOn ?? false, onChanged: (_) => onToggle?.call())
      else if (rightLabel != null)
        Text(rightLabel!, style: AppTypography.poppins(size: 12, weight: FontWeight.w600, color: rightColor ?? AppColors.gray600))
      else
        const IconChev(color: AppColors.gray400),
            ],
          ),
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController first;
  late final TextEditingController last;
  late final TextEditingController email;
  late final TextEditingController phone;
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    first = TextEditingController();
    last = TextEditingController();
    email = TextEditingController();
    phone = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final u = context.read<AppState>().user;
    if (first.text.isEmpty) {
      first.text = u.first;
      last.text = u.last;
      email.text = u.email;
      phone.text = u.phone;
      _photoUrl = u.photoUrl;
    }
  }

  @override
  void dispose() {
    first.dispose();
    last.dispose();
    email.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();

    return ScreenScaffold(
      background: AppColors.cream,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          children: [
            Row(
              children: [
                BackButtonCircle(onTap: () => app.go('profile')),
                Expanded(child: Text('Edit Profile', style: AppTypography.section(15), textAlign: TextAlign.center)),
                const SizedBox(width: 42),
              ],
            ),
            const SizedBox(height: 24),
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                UserAvatar(
                  user: UserProfile(
                    first: first.text,
                    last: last.text,
                    email: email.text,
                    photoUrl: _photoUrl,
                  ),
                  size: 110,
                  radius: 32,
                  fontSize: 44,
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(side: BorderSide(color: AppColors.cream, width: 3)),
                    child: const Padding(padding: EdgeInsets.all(8), child: IconCamera(color: AppColors.gDark)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Tap the camera to upload a new photo', style: AppTypography.body(13)),
            const SizedBox(height: 24),
            _LabeledInput(label: 'First name', controller: first),
            const SizedBox(height: 14),
            _LabeledInput(label: 'Last name', controller: last),
            const SizedBox(height: 14),
            _LabeledInput(label: 'Email address', controller: email),
            const SizedBox(height: 14),
            _LabeledInput(label: 'Phone (optional)', controller: phone),
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: () {
                app.updateUser(UserProfile(
                  first: first.text,
                  last: last.text,
                  email: email.text,
                  phone: phone.text,
                  photoUrl: _photoUrl,
                ));
                app.go('profile');
              },
              child: const Row(mainAxisSize: MainAxisSize.min, children: [IconCheck(color: Colors.white), SizedBox(width: 8), Text('Save changes')]),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledInput extends StatelessWidget {
  const _LabeledInput({required this.label, required this.controller});
  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTypography.poppins(size: 11.5, weight: FontWeight.w600, color: AppColors.gray600, letterSpacing: 0.5)),
        const SizedBox(height: 6),
        SagingInput(controller: controller, paddingLeft: 16),
      ],
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final s = app.settings;

    return ScreenScaffold(
      background: AppColors.cream,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BackButtonCircle(onTap: () => app.go('profile')),
                const SizedBox(width: 12),
                Text('Settings', style: AppTypography.title(20)),
              ],
            ),
            const SizedBox(height: 16),
            _SectionTitle('Detection'),
            _MenuList(children: [
              _MenuItem(icon: const IconWifiOff(), label: 'Offline mode (TFLite)', toggle: true, toggleOn: s.offline, onToggle: () => app.toggleSetting('offline')),
              _MenuItem(icon: const IconSparkle(), label: 'Auto-save scans', toggle: true, toggleOn: s.autosave, onToggle: () => app.toggleSetting('autosave')),
              _MenuItem(icon: const IconAlert(), label: 'Strict quality check', toggle: true, toggleOn: s.strict, onToggle: () => app.toggleSetting('strict')),
            ]),
            _SectionTitle('Notifications'),
            _MenuList(children: [
              _MenuItem(icon: const IconBell(), label: 'Push notifications', toggle: true, toggleOn: s.push, onToggle: () => app.toggleSetting('push')),
              _MenuItem(icon: const IconMail(), label: 'Email summaries', toggle: true, toggleOn: s.email, onToggle: () => app.toggleSetting('email')),
            ]),
            _SectionTitle('Data'),
            _MenuList(children: [
              _MenuItem(
                icon: const IconTrash(),
                label: 'Clear scan history',
                danger: true,
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Clear scan history?', style: AppTypography.title(18)),
                      content: Text(
                        'This removes all saved scans for your account. This cannot be undone.',
                        style: AppTypography.body(14, height: 1.45),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text('Clear', style: AppTypography.poppins(size: 14, weight: FontWeight.w600, color: AppColors.red)),
                        ),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    await app.clearAllHistory();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Scan history cleared.', style: AppTypography.poppins(size: 14, color: Colors.white)),
                          backgroundColor: AppColors.gEmerald,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                },
              ),
              const _MenuItem(icon: IconShield(), label: 'Privacy policy'),
              const _MenuItem(icon: IconInfo(), label: 'About SagingAI', rightLabel: 'v2.1.0'),
            ]),
            SagingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: AppColors.gLeaf.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                        child: const IconWifiOff(color: AppColors.gEmerald),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Offline AI detection', style: AppTypography.section(14)),
                          Text('TFLite models, on-device', style: AppTypography.body(11)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('SagingAI runs both models locally. Your photos and scans never leave your phone.', style: AppTypography.body(12.5, height: 1.5)),
                  const SizedBox(height: 10),
                  const Wrap(
                    spacing: 8,
                    children: [
                      Pill(label: 'DiseaseNet v2.1 · 4.2MB', color: AppColors.gDark, bg: Color(0x2E2ECC71)),
                      Pill(label: 'RipeNet v2.1 · 3.1MB', color: Color(0xFF7C4A0A), bg: Color(0x38F7C948)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () async {
                await context.read<AuthService>().signOut();
                app.clearUserSession();
                if (context.mounted) app.go('login');
              },
              icon: const IconLogout(color: AppColors.red),
              label: Text('Log out', style: AppTypography.poppins(size: 14, weight: FontWeight.w700, color: AppColors.red)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: BorderSide(color: AppColors.red.withValues(alpha: 0.18)),
                backgroundColor: AppColors.red.withValues(alpha: 0.08),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
            const SizedBox(height: 24),
            Center(child: Text('SagingAI · made for Filipino banana farmers', style: AppTypography.mono(size: 11, color: AppColors.gray400))),
          ],
        ),
      ),
    );
  }
}
