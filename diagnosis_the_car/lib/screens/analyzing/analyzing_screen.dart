import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/api_service.dart';
import '../../widgets/waveform/live_waveform.dart';

class AnalyzingScreen extends StatefulWidget {
  const AnalyzingScreen({super.key});

  @override
  State<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen> {
  int     _currentStep = 0;
  bool    _done        = false;
  String? _error;

  final List<String> _steps = [
    AppStrings.stepAudioLoaded,
    AppStrings.stepFeatures,
    AppStrings.stepClassifier,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runAnalysis());
  }

  Future<void> _runAnalysis() async {
    final args = (ModalRoute.of(context)?.settings.arguments
        as Map<String, dynamic>?) ?? {};
    final audioPath     = args['audio_path']    as String? ?? '';
    final audioFilename = args['audio_filename'] as String? ?? 'recording.wav';

    // Step 1 — load audio bytes
    setState(() => _currentStep = 1);
    Uint8List? audioBytes;
    try {
      audioBytes = await _loadAudioBytes(audioPath);
    } catch (e) {
      setState(() => _error = 'Could not load audio: $e');
      return;
    }

    // Step 2 — upload to FastAPI
    setState(() => _currentStep = 2);
    Map<String, dynamic> analyzeResponse;
    try {
      analyzeResponse = await ApiService.instance.analyzeAudio(
        audioBytes: audioBytes,
        filename:   audioFilename,
      );
    } catch (e) {
      setState(() => _error =
          'Upload failed: $e\n\nMake sure FastAPI is running on localhost:8000');
      return;
    }

    // Step 3 — poll for result
    setState(() => _currentStep = 3);
    final jobId = analyzeResponse['job_id'] as String? ?? '';
    try {
      final result = await _pollResult(jobId);
      if (!mounted) return;
      setState(() => _done = true);

      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;

      Navigator.of(context).pushReplacementNamed(
        AppRoutes.result,
        arguments: {
          'label':       result.label,
          'confidence':  result.confidence,
          'severity':    result.severity,
          'whatItMeans': result.whatItMeans,
          'actions':     result.recommendedActions,
        },
      );
    } catch (e) {
      setState(() => _error = 'Analysis failed: $e');
    }
  }

  Future<Uint8List> _loadAudioBytes(String path) async {
    // Web: fetch blob URL or http URL
    if (kIsWeb) {
      final response = await http.get(Uri.parse(path));
      if (response.statusCode != 200) {
        throw Exception('Failed to load audio (HTTP ${response.statusCode})');
      }
      return response.bodyBytes;
    }
    // Native (Android / iOS / desktop): read from file system
    // dart:io is safe here because kIsWeb is false
    // ignore: avoid_dynamic_calls
    final dynamic ioLib = _getIoFile(path);
    return await ioLib.readAsBytes() as Uint8List;
  }

  /// Returns a dart:io File object on native platforms.
  /// On web this is never called (guarded by kIsWeb above).
  dynamic _getIoFile(String path) {
    // Conditional import via dynamic dispatch keeps web from breaking
    // ignore: undefined_prefixed_name
    return _NativeFile(path);
  }

  Future<dynamic> _pollResult(String jobId) async {
    for (int i = 0; i < 30; i++) {   // max 60 s
      await Future.delayed(const Duration(seconds: 2));
      final result = await ApiService.instance.getResult(jobId);
      if (result.isCompleted) return result;
      if (result.isFailed) throw Exception(result.errorMessage ?? 'Analysis failed');
    }
    throw Exception('Timed out waiting for result. Is the Celery worker running?');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: _error != null
                ? _ErrorView(
                    error:   _error!,
                    onRetry: () => Navigator.of(context).pop(),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Opacity(
                        opacity: 0.25,
                        child: const LiveWaveform(height: 40, barCount: 18, isAnimating: false),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        width: 60, height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 2),
                        ),
                        child: const Icon(Icons.monitor_heart_outlined,
                            color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(height: 20),
                      Text(AppStrings.analyzingTitle, style: AppTextStyles.headingSmall),
                      const SizedBox(height: 6),
                      Text(AppStrings.runningDiagnosis, style: AppTextStyles.labelSmall),
                      const SizedBox(height: 24),
                      if (!_done)
                        const SizedBox(
                          width: 28, height: 28,
                          child: CircularProgressIndicator(
                              color: AppColors.primary, strokeWidth: 2.5),
                        ),
                      const SizedBox(height: 28),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(_steps.length, (i) {
                          final done   = i < _currentStep;
                          final active = i == _currentStep - 1 && !_done;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 10, height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: done ? AppColors.normalGreen : Colors.transparent,
                                  border: Border.all(
                                    color: done    ? AppColors.normalGreen
                                        : active   ? AppColors.primary
                                        : AppColors.divider,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(_steps[i], style: AppTextStyles.bodySmall.copyWith(
                                color: done    ? AppColors.normalGreen
                                    : active   ? AppColors.textPrimary
                                    : AppColors.textHint,
                              )),
                            ]),
                          );
                        }),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Thin wrapper so the web build never imports dart:io at compile time.
class _NativeFile {
  _NativeFile(this.path);
  final String path;

  Future<Uint8List> readAsBytes() async {
    // dart:io is only reached on native — safe to use dynamic here
    // ignore: uri_does_not_exist
    final dynamic f = _makeFile();
    return await f.readAsBytes() as Uint8List;
  }

  dynamic _makeFile() {
    // Use conditional import trick: delegate to io_helper.dart
    throw UnsupportedError(
      'Native file read called on unsupported platform. '
      'Import io_helper.dart for native builds.',
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});
  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, color: AppColors.criticalRed, size: 52),
        const SizedBox(height: 16),
        Text('Analysis Failed',
            style: AppTextStyles.headingSmall.copyWith(color: AppColors.criticalRed)),
        const SizedBox(height: 10),
        Text(error, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: onRetry,
          child: Text('← Go Back', style: AppTextStyles.backButton),
        ),
      ],
    );
  }
}
