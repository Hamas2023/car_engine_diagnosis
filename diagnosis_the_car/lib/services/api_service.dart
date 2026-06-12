import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../models/scan_result.dart';
import '../models/scan_history_item.dart';

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  // ── Change this to your FastAPI server IP when testing on device ──────────
  // For Chrome (flutter run -d chrome): http://localhost:8000
  // For Android emulator:               http://10.0.2.2:8000
  // For real device on same WiFi:       http://192.168.x.x:8000
  static const String _baseUrl = 'http://localhost:8000';

  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl:        _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Accept': 'application/json'},
    ),
  )..interceptors.add(LogInterceptor(responseBody: true));

  // ── POST /analyze ─────────────────────────────────────────────────────────
  // Send audio file → get back job_id immediately
  Future<Map<String, dynamic>> analyzeAudio({
    required Uint8List audioBytes,
    required String    filename,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        audioBytes,
        filename: filename,
        contentType: DioMediaType('audio', _extensionType(filename)),
      ),
    });

    final response = await _dio.post('/analyze', data: formData);
    return response.data as Map<String, dynamic>;
  }

  // ── GET /results/{job_id} ─────────────────────────────────────────────────
  // Poll until status = completed or failed
  Future<ScanResult> getResult(String jobId) async {
    final response = await _dio.get('/results/$jobId');
    return ScanResult.fromJson(response.data as Map<String, dynamic>);
  }

  // ── GET /history ──────────────────────────────────────────────────────────
  Future<List<ScanHistoryItem>> getHistory({int page = 1}) async {
    final response = await _dio.get(
      '/history',
      queryParameters: {'page': page, 'page_size': 20},
    );
    final data = response.data as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>? ?? [];
    return items
        .map((e) => ScanHistoryItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _extensionType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    return switch (ext) {
      'wav'  => 'wav',
      'mp3'  => 'mpeg',
      'm4a'  => 'm4a',
      'ogg'  => 'ogg',
      _      => 'wav',
    };
  }
}
