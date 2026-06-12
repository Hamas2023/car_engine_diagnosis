class ScanHistoryItem {
  const ScanHistoryItem({
    required this.scanId,
    required this.label,
    required this.status,
    required this.confidence,
    required this.audioFilename,
    required this.createdAt,
  });

  final String   scanId;
  final String   label;
  final String   status;       // normal | warning | critical
  final double   confidence;
  final String   audioFilename;
  final DateTime createdAt;

  factory ScanHistoryItem.fromJson(Map<String, dynamic> json) {
    return ScanHistoryItem(
      scanId:        json['scan_id']       ?? '',
      label:         json['label']         ?? 'Unknown',
      status:        json['status']        ?? 'normal',
      confidence:    (json['confidence']   ?? 0.0).toDouble(),
      audioFilename: json['audio_filename']?? '',
      createdAt:     DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  String get formattedDate {
    final d = createdAt;
    final months = ['Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    final h = d.hour.toString().padLeft(2,'0');
    final m = d.minute.toString().padLeft(2,'0');
    return '${months[d.month - 1]} ${d.day} · $h:$m';
  }
}
