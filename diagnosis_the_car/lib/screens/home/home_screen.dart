import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/scan_history_item.dart';
import '../../services/api_service.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/section_divider.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/logo/app_logo.dart';
import '../../widgets/recording/mic_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ScanStatus _lastScanStatus = ScanStatus.pending;
  bool _loadingLastScan = true;

  @override
  void initState() {
    super.initState();
    _loadLastScan();
  }

  Future<void> _loadLastScan() async {
    try {
      final history = await ApiService.instance.getHistory();
      if (!mounted) return;
      if (history.isNotEmpty) {
        final latest = history.first;
        setState(() {
          _lastScanStatus = _toScanStatus(latest.status);
          _loadingLastScan = false;
        });
      } else {
        setState(() => _loadingLastScan = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingLastScan = false);
    }
  }

  ScanStatus _toScanStatus(String s) => switch (s.toLowerCase()) {
        'warning'  => ScanStatus.warning,
        'critical' => ScanStatus.critical,
        'pending'  => ScanStatus.pending,
        _          => ScanStatus.normal,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const _AppDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(),
            const SectionDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  const AppLogo(size: LogoSize.small),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.appName, style: AppTextStyles.headingMedium),
                      Text(AppStrings.appTagline, style: AppTextStyles.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
            const SectionDivider(),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MicButton(
                    onTap: () async {
                      await Navigator.of(context).pushNamed(AppRoutes.recording);
                      // Refresh last scan when returning from recording
                      _loadLastScan();
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(AppStrings.tapToRecord, style: AppTextStyles.bodySmall),
                  const SizedBox(height: 4),
                  Text(AppStrings.holdNearEngine, style: AppTextStyles.labelHint),
                ],
              ),
            ),
            const SectionDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  AppButton(
                    label: AppStrings.uploadAudio,
                    variant: AppButtonVariant.outline,
                    icon: Icons.upload_file,
                    onTap: () => _onUpload(context),
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: AppStrings.viewHistory,
                    variant: AppButtonVariant.outline,
                    icon: Icons.history,
                    onTap: () async {
                      await Navigator.of(context).pushNamed(AppRoutes.history);
                      // Refresh after returning from history
                      _loadLastScan();
                    },
                  ),
                ],
              ),
            ),
            const SectionDivider(),
            // ── Last scan row — now dynamic ───────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppStrings.lastScan, style: AppTextStyles.labelSmall),
                  _loadingLastScan
                      ? const SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 1.5, color: AppColors.primary),
                        )
                      : StatusBadge(status: _lastScanStatus),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _onUpload(BuildContext context) {
    // TODO: FilePicker.platform.pickFiles(type: FileType.audio)
  }
}

// ── Top bar ───────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Scaffold.of(context).openDrawer(),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _line(18), const SizedBox(height: 5),
                  _line(12), const SizedBox(height: 5),
                  _line(18),
                ],
              ),
            ),
          ),
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primarySurface,
              border: Border.all(color: AppColors.primary, width: 1),
            ),
            child: const Icon(Icons.person_outline,
                color: AppColors.primaryLight, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _line(double width) => Container(
        width: width, height: 2,
        decoration: BoxDecoration(
          color: AppColors.textSecondary,
          borderRadius: BorderRadius.circular(1),
        ),
      );
}

// ── App Drawer ────────────────────────────────────────────────────────────────

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surface,
      width: MediaQuery.of(context).size.width * 0.78,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DrawerHeader(),
            const SectionDivider(verticalPadding: 0),
            const SizedBox(height: 8),
            _DrawerItem(
              icon: Icons.home_outlined,
              label: 'Home',
              isActive: true,
              onTap: () => Navigator.of(context).pop(),
            ),
            _DrawerItem(
              icon: Icons.mic_none_outlined,
              label: 'New Scan',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.recording);
              },
            ),
            _DrawerItem(
              icon: Icons.upload_file_outlined,
              label: 'Upload Audio',
              onTap: () {
                Navigator.of(context).pop();
                // TODO: trigger file picker
              },
            ),
            _DrawerItem(
              icon: Icons.history,
              label: 'Scan History',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRoutes.history);
              },
            ),
            const SizedBox(height: 8),
            const SectionDivider(verticalPadding: 0),
            const SizedBox(height: 8),
            _DrawerItem(
              icon: Icons.info_outline,
              label: 'About',
              onTap: () {
                Navigator.of(context).pop();
                // Small delay so drawer finishes closing before dialog opens
                Future.delayed(const Duration(milliseconds: 200), () {
                  if (context.mounted) _showAbout(context);
                });
              },
            ),
            const Spacer(),
            const SectionDivider(verticalPadding: 0),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Version 1.0.0', style: AppTextStyles.labelHint),
            ),
          ],
        ),
      ),
    );
  }

  // ── FIX: About dialog — Close button now properly pops the dialog ──────────
  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text('Diagnosis The Car', style: AppTextStyles.headingSmall),
        content: Text(
          'AI-powered engine sound analyzer.\nDetect issues early before they become costly repairs.',
          style: AppTextStyles.bodySmall,
        ),
        actions: [
          TextButton(
            // FIX: use dialogContext (the builder's context) not the outer context
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('Close',
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.primaryLight)),
          ),
        ],
      ),
    );
  }
}

// ── Drawer header ─────────────────────────────────────────────────────────────

class _DrawerHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary, width: 1),
            ),
            child: const Icon(Icons.monitor_heart_outlined,
                color: AppColors.primaryLight, size: 24),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('DIAGNOSIS', style: AppTextStyles.headingSmall),
              Text('THE CAR',
                  style: AppTextStyles.brandTagline
                      .copyWith(fontSize: 9, letterSpacing: 2.5)),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(Icons.close, color: AppColors.textSecondary, size: 20),
          ),
        ],
      ),
    );
  }
}

// ── Drawer item ───────────────────────────────────────────────────────────────

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData     icon;
  final String       label;
  final VoidCallback onTap;
  final bool         isActive;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primarySurface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isActive
              ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20,
                color: isActive ? AppColors.primaryLight : AppColors.textSecondary),
            const SizedBox(width: 14),
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isActive ? AppColors.primaryLight : AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
