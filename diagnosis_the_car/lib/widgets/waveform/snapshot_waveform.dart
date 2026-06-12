import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class SnapshotWaveform extends StatelessWidget {
  const SnapshotWaveform({
    super.key,
    required this.amplitudes,
    this.height       = 48,
    this.anomalyStart = 0.55,  // 0.0 – 1.0 position of detected anomaly
    this.anomalyEnd   = 0.75,
  });

  final List<double> amplitudes;  // 0.0 – 1.0 per bar
  final double       height;
  final double       anomalyStart;
  final double       anomalyEnd;

  @override
  Widget build(BuildContext context) {
    final barCount = amplitudes.length;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(barCount, (i) {
          final position = i / barCount;
          final isAnomaly = position >= anomalyStart && position <= anomalyEnd;
          final barH = (amplitudes[i] * height).clamp(3.0, height);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Container(
                height: barH,
                decoration: BoxDecoration(
                  color: isAnomaly
                      ? AppColors.waveformPeak
                      : AppColors.waveformDim,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Default snapshot data (use real data from API in production) ──────────────

const List<double> kDefaultSnapshot = [
  0.15, 0.30, 0.20, 0.10, 0.25, 0.18, 0.35, 0.22, 0.12,
  0.40, 0.28, 0.15, 0.55, 0.80, 0.95, 1.00, 0.90, 0.75,
  0.60, 0.40, 0.30, 0.20, 0.38, 0.25, 0.18, 0.30, 0.22, 0.15,
];
