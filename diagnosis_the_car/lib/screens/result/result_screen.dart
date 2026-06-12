import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/section_divider.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/result/confidence_bar.dart';
import '../../widgets/result/recommendation_list.dart';
import '../../widgets/result/severity_icon.dart';
import '../../widgets/waveform/snapshot_waveform.dart';

// ─────────────────────────────────────────────────────────
//  COLOUR CONSTANTS
// ─────────────────────────────────────────────────────────
const _kBg      = Color(0xFF0A0A0F);
const _kCard    = Color(0xFF111118);
const _kBorder  = Color(0xFF1E1E2E);
const _kPurple  = Color(0xFF8B5CF6);
const _kGreen   = Color(0xFF22C55E);
const _kRed     = Color(0xFFEF4444);
const _kOrange  = Color(0xFFF59E0B);
const _kBlue    = Color(0xFF3B82F6);
const _kTextMid = Color(0xFF9CA3AF);
const _kTextHi  = Colors.white;

// ─────────────────────────────────────────────────────────
//  SCAN STATUS ENUM  (same as used by SeverityIcon / StatusBadge)
// ─────────────────────────────────────────────────────────
enum ScanStatus { normal, warning, critical }

// ─────────────────────────────────────────────────────────
//  RESULT SCREEN
//
//  Receives data via Navigator arguments (Map<String, dynamic>)
//  pushed from AnalyzingScreen:
//
//    Navigator.pushNamed(context, AppRoutes.result, arguments: {
//      'label'       : 'Bearing Fault',   // String  – class name from model
//      'confidence'  : 87.3,              // double  – 0-100
//      'severity'    : 'critical',        // String  – 'normal'|'warning'|'critical'
//      'whatItMeans' : ['The model detected...'],  // List<String>
//      'actions'     : ['Inspect the bearing...'], // List<String>
//    });
// ─────────────────────────────────────────────────────────
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  // ── derive colour from status ────────────────────────────
  Color _statusColor(ScanStatus s) => switch (s) {
        ScanStatus.normal   => _kGreen,
        ScanStatus.warning  => _kOrange,
        ScanStatus.critical => _kRed,
      };

  // ── derive icon from status ──────────────────────────────
  IconData _statusIcon(ScanStatus s) => switch (s) {
        ScanStatus.normal   => Icons.check_circle,
        ScanStatus.warning  => Icons.warning_amber_rounded,
        ScanStatus.critical => Icons.warning_rounded,
      };

  // ── derive headline from status ──────────────────────────
  String _headline(ScanStatus s) => switch (s) {
        ScanStatus.normal   => 'Normal Condition',
        ScanStatus.warning  => 'Possible Issue',
        ScanStatus.critical => 'Fault Detected',
      };

  // ── waveform bar heights (rising → peak → falling) ───────
  static const List<double> _waveHeights = [
    0.15, 0.20, 0.25, 0.20, 0.18,
    0.30, 0.45, 0.55, 0.65, 0.75,
    0.85, 0.90, 0.95, 1.00, 0.90,
    0.80, 0.70, 0.60, 0.50, 0.40,
    0.35, 0.25, 0.20, 0.15,
  ];

  // ────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {

    // ── 1. Read navigation arguments passed from AnalyzingScreen ──
    final args = (ModalRoute.of(context)?.settings.arguments
            as Map<String, dynamic>?) ??
        {};

    final label       = args['label']       as String? ?? 'Unknown';
    final confidence  = args['confidence']  as double? ?? 0.0;
    final severityStr = args['severity']    as String? ?? 'normal';
    final whatItMeans = (args['whatItMeans'] as List?)?.cast<String>() ?? [];
    final actions     = (args['actions']    as List?)?.cast<String>() ?? [];

    // ── 2. Map severity string → ScanStatus enum ──────────
    final status = switch (severityStr) {
      'warning'  => ScanStatus.warning,
      'critical' => ScanStatus.critical,
      _          => ScanStatus.normal,
    };

    final color = _statusColor(status);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Top bar ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    // ── 3. Back clears the full navigation stack ──
                    onTap: () => Navigator.of(context)
                        .pushNamedAndRemoveUntil(
                            AppRoutes.home, (_) => false),
                    child: Text(
                      '← Back',
                      style: AppTextStyles.backButton,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    AppStrings.scanResult,
                    style: AppTextStyles.headingSmall,
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),

            const SectionDivider(),

            // ── Scrollable body ──────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // ── STATUS CARD ────────────────────────
                    _Card(
                      child: Column(
                        children: [

                          // Icon with coloured glow ring
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color.withOpacity(0.12),
                            ),
                            child: Icon(
                              _statusIcon(status),
                              size: 52,
                              color: color,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Headline  e.g. "Fault Detected"
                          Text(
                            _headline(status),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Sub-label  e.g. "Bearing Fault"
                          Text(
                            label,
                            style: const TextStyle(
                              color: _kTextMid,
                              fontSize: 15,
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Waveform snapshot label
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppStrings.waveformSnapshot,
                              style: AppTextStyles.labelSmall,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Waveform widget (uses existing SnapshotWaveform
                          // OR falls back to the inline _WaveformBar below)
                          _WaveformBar(
                            heights: _waveHeights,
                            color: color,
                          ),

                          const SizedBox(height: 22),

                          // Confidence row
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Confidence',
                                style: TextStyle(
                                    color: _kTextMid, fontSize: 14),
                              ),
                              Text(
                                '${confidence.toStringAsFixed(0)}%',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          // Confidence bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: confidence / 100,
                              minHeight: 10,
                              backgroundColor: Colors.white10,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(color),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    const SectionDivider(),
                    const SizedBox(height: 16),

                    // ── 4. WHAT IT MEANS – dynamic list from args ──
                    if (whatItMeans.isNotEmpty) ...[
                      RecommendationList(
                        title: AppStrings.whatItMeans,
                        items: whatItMeans,
                        bulletColor: AppColors.primaryLight,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ── 5. RECOMMENDED ACTIONS – dynamic list from args ──
                    if (actions.isNotEmpty) ...[
                      RecommendationList(
                        title: AppStrings.recommendedAct,
                        items: actions,
                        bulletColor: AppColors.primary,
                      ),
                      const SizedBox(height: 16),
                    ],

                    const SectionDivider(),
                    const SizedBox(height: 16),

                    // ── MODEL INFO ROW ─────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.track_changes,
                            label: 'Model Accuracy',
                            value: '92.47%',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.analytics_outlined,
                            label: 'Target Variable',
                            value: 'Condition',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ── CLASS LABELS ───────────────────────
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Class Labels',
                            style: TextStyle(
                              color: _kPurple,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 16),
                          _ClassLabel(color: _kGreen,  label: 'Normal'),
                          _ClassLabel(color: _kRed,    label: 'Bearing Fault'),
                          _ClassLabel(color: _kOrange, label: 'Gear Fault'),
                          _ClassLabel(
                              color: _kBlue,
                              label: 'Imbalance Fault',
                              last: true),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── ACTION BUTTONS ─────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: AppStrings.saveReport,
                            // ── 6. Save → SnackBar + TODO storage ──
                            onTap: () => _onSave(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            label: AppStrings.share,
                            variant: AppButtonVariant.outline,
                            icon: Icons.share_outlined,
                            // ── 7. Share TODO ───────────────
                            onTap: () => _onShare(context),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 6. Save handler ─────────────────────────────────────────
  void _onSave(BuildContext context) {
    // TODO: call storage_service.saveScan()
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report saved to history')),
    );
  }

  // ── 7. Share handler ────────────────────────────────────────
  void _onShare(BuildContext context) {
    // TODO: Share.share(reportText)
  }
}

// ─────────────────────────────────────────────────────────
//  SHARED WIDGETS
// ─────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _kBorder),
        ),
        child: child,
      );
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _kBorder),
        ),
        child: Column(
          children: [
            Icon(icon, color: _kPurple, size: 32),
            const SizedBox(height: 10),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: _kTextMid, fontSize: 12)),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    color: _kPurple,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      );
}

class _ClassLabel extends StatelessWidget {
  final Color color;
  final String label;
  final bool last;
  const _ClassLabel({
    required this.color,
    required this.label,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 14),
        child: Row(
          children: [
            CircleAvatar(radius: 5, backgroundColor: color),
            const SizedBox(width: 12),
            Text(label,
                style: const TextStyle(
                    color: _kTextHi,
                    fontSize: 15,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      );
}

// Inline waveform – used instead of SnapshotWaveform so the
// bar colour reacts to the current scan status.
// If you prefer to use your existing SnapshotWaveform widget,
// replace _WaveformBar with:
//   SnapshotWaveform(amplitudes: kDefaultSnapshot)
class _WaveformBar extends StatelessWidget {
  final List<double> heights; // 0.0 – 1.0
  final Color color;
  const _WaveformBar({required this.heights, required this.color});

  @override
  Widget build(BuildContext context) {
    const maxH = 72.0;
    const barW = 6.0;
    return Container(
      height: maxH,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: heights.map((h) {
          return Container(
            width: barW,
            height: (maxH - 16) * h,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(barW),
            ),
          );
        }).toList(),
      ),
    );
  }
}