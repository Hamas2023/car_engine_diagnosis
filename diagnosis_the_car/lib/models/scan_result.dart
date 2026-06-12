class ScanResult {
  const ScanResult({
    required this.scanId,
    required this.jobId,
    required this.status,
    required this.label,
    required this.confidence,
    required this.severity,
    required this.whatItMeans,
    required this.recommendedActions,
    this.errorMessage,
  });

  final String       scanId;
  final String       jobId;
  final String       status;       // pending | processing | completed | failed
  final String       label;        // "Engine knocking detected"
  final double       confidence;   // 0.0 – 1.0
  final String       severity;     // normal | warning | critical
  final List<String> whatItMeans;
  final List<String> recommendedActions;
  final String?      errorMessage;

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    final details = json['details'] as Map<String, dynamic>? ?? {};
    return ScanResult(
      scanId:             json['scan_id']       ?? '',
      jobId:              json['job_id']         ?? '',
      status:             json['status']         ?? 'pending',
      label:              json['label']          ?? 'Unknown',
      confidence:         (json['confidence']    ?? 0.0).toDouble(),
      severity:           details['severity']    ?? 'normal',
      whatItMeans:        List<String>.from(details['what_it_means']        ?? []),
      recommendedActions: List<String>.from(details['recommended_actions']  ?? []),
      errorMessage:       json['error_message'],
    );
  }

  bool get isCompleted => status == 'completed';
  bool get isFailed    => status == 'failed';
  bool get isPending   => status == 'pending' || status == 'processing';
}
