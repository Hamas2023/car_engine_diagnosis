import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/scan_history_item.dart';
import '../../services/api_service.dart';
import '../../widgets/common/section_divider.dart';
import '../../widgets/common/status_badge.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<ScanHistoryItem>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = ApiService.instance.getHistory();
  }

  void _refresh() {
    setState(() {
      _historyFuture = ApiService.instance.getHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Text('← Back', style: AppTextStyles.backButton),
                  ),
                  const Spacer(),
                  Text(AppStrings.scanHistory, style: AppTextStyles.headingSmall),
                  const Spacer(flex: 2),
                  GestureDetector(
                    onTap: _refresh,
                    child: const Icon(Icons.refresh,
                        color: AppColors.textSecondary, size: 20),
                  ),
                ],
              ),
            ),
            const SectionDivider(),

            // ── List ─────────────────────────────────────────────────────
            Expanded(
              child: FutureBuilder<List<ScanHistoryItem>>(
                future: _historyFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }
                  if (snapshot.hasError) {
                    return _ErrorState(
                      message: snapshot.error.toString(),
                      onRetry: _refresh,
                    );
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) return const _EmptyState();
                  return ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const SectionDivider(verticalPadding: 0),
                    itemBuilder: (context, i) => _HistoryRow(item: items[i]),
                  );
                },
              ),
            ),

            // ── Footer hint ──────────────────────────────────────────────
            const SectionDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(AppStrings.tapToViewDetail, style: AppTextStyles.labelHint),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Individual history row ────────────────────────────────────────────────────

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.item});
  final ScanHistoryItem item;

  ScanStatus get _scanStatus => switch (item.status.toLowerCase()) {
        'warning'  => ScanStatus.warning,
        'critical' => ScanStatus.critical,
        _          => ScanStatus.normal,
      };

  Color get _dotColor => switch (_scanStatus) {
        ScanStatus.normal   => AppColors.normalGreen,
        ScanStatus.warning  => AppColors.warningAmber,
        ScanStatus.critical => AppColors.criticalRed,
        ScanStatus.pending  => AppColors.textHint,
      };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(
          AppRoutes.result,
          arguments: {
            'scanId':      item.scanId,
            'label':       item.label,
            'confidence':  item.confidence,
            'severity':    item.status,
            'whatItMeans': <String>[],
            'actions':     <String>[],
            'fromHistory': true,
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 8, height: 8,
              decoration: BoxDecoration(color: _dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.label,           style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 2),
                  Text(item.formattedDate,   style: AppTextStyles.historyDate),
                ],
              ),
            ),
            StatusBadge(status: _scanStatus),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppColors.textHint, size: 18),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.history, color: AppColors.textHint, size: 48),
          const SizedBox(height: 16),
          Text(AppStrings.noHistory,
              style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ── Error state ───────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String       message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined, color: AppColors.criticalRed, size: 48),
            const SizedBox(height: 16),
            Text('Could not load history.\nCheck your connection.',
                style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            TextButton(
              onPressed: onRetry,
              child: Text('Retry',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.primaryLight)),
            ),
          ],
        ),
      ),
    );
  }
}
