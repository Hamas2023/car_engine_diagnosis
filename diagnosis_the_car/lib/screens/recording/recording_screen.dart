import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/audio_recorder.dart';
import '../../widgets/common/section_divider.dart';
import '../../widgets/recording/stop_button.dart';
import '../../widgets/waveform/live_waveform.dart';

class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key});

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  final _recorder = AudioRecorderService.instance;
  Timer?  _timer;
  int     _elapsed     = 0;
  bool    _isRecording = false;
  bool    _starting    = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startRecording();
  }

  Future<void> _startRecording() async {
    try {
      await _recorder.startRecording();
      if (!mounted) return;
      setState(() { _isRecording = true; _starting = false; });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsed++);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _starting = false; });
    }
  }

  Future<void> _onStop() async {
    _timer?.cancel();
    setState(() => _isRecording = false);
    final path = await _recorder.stopRecording();
    if (!mounted) return;
    if (path == null) {
      setState(() => _error = 'Recording failed — no audio captured');
      return;
    }
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.analyzing,
      arguments: {
        'audio_path':     path,
        'audio_filename': 'engine_${DateTime.now().millisecondsSinceEpoch}.wav',
        'duration':       _elapsed,
      },
    );
  }

  String get _formatted {
    final m = (_elapsed ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsed % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () { _timer?.cancel(); _recorder.stopRecording(); Navigator.of(context).pop(); },
                    child: Text('← Back', style: AppTextStyles.backButton),
                  ),
                  if (_isRecording) Row(children: [
                    Container(width: 8, height: 8,
                        decoration: const BoxDecoration(color: AppColors.recordRed, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(AppStrings.recording, style: AppTextStyles.recordingStatus),
                  ]),
                ],
              ),
            ),
            const SectionDivider(),
            Expanded(
              child: _starting
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : _error != null
                      ? Center(child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.mic_off, color: AppColors.criticalRed, size: 48),
                            const SizedBox(height: 12),
                            Text(_error!, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
                            const SizedBox(height: 20),
                            GestureDetector(onTap: () => Navigator.of(context).pop(),
                                child: Text('Go Back', style: AppTextStyles.backButton)),
                          ]),
                        ))
                      : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          LiveWaveform(height: 80, barCount: 30, isAnimating: _isRecording),
                          const SizedBox(height: 32),
                          Text(_formatted, style: AppTextStyles.timer),
                          const SizedBox(height: 16),
                          Text(AppStrings.listening, style: AppTextStyles.bodySmall),
                        ]),
            ),
            if (!_starting && _error == null) ...[
              StopButton(onTap: _onStop),
              const SizedBox(height: 8),
              Text(AppStrings.tapToStop, style: AppTextStyles.labelHint),
            ],
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
