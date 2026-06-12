import 'package:record/record.dart';

class AudioRecorderService {
  AudioRecorderService._();
  static final AudioRecorderService instance = AudioRecorderService._();

  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<void> startRecording() async {
    if (!await hasPermission()) {
      throw Exception('Microphone permission denied');
    }
    await _recorder.start(
      const RecordConfig(
        encoder:     AudioEncoder.wav,
        sampleRate:  22050,
        numChannels: 1,
      ),
      path: 'engine_recording.wav',
    );
    _isRecording = true;
  }

  // Returns file path (native) or blob URL (web)
  Future<String?> stopRecording() async {
    final path = await _recorder.stop();
    _isRecording = false;
    return path;
  }

  Future<void> dispose() => _recorder.dispose();
}
