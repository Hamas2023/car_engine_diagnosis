class AppStrings {
  AppStrings._();

  // ── Brand ────────────────────────────────────────────────────────────────
  static const String appName       = 'DIAGNOSIS';
  static const String appSubtitle   = 'THE CAR';
  static const String appTagline    = 'Detect engine issues early';

  // ── Splash ───────────────────────────────────────────────────────────────
  static const String loading       = 'Loading...';

  // ── Home ─────────────────────────────────────────────────────────────────
  static const String tapToRecord   = 'Tap to record sound';
  static const String holdNearEngine= 'Hold phone near engine';
  static const String uploadAudio   = 'Upload Audio File';
  static const String viewHistory   = 'View Scan History';
  static const String lastScan      = 'Last scan';

  // ── Recording ────────────────────────────────────────────────────────────
  static const String recording     = 'Recording';
  static const String listening     = 'Listening to your engine...';
  static const String tapToStop     = 'Tap to stop';

  // ── Analyzing ────────────────────────────────────────────────────────────
  static const String analyzingTitle  = 'Analyzing Sound...';
  static const String runningDiagnosis= 'Running AI diagnosis';
  static const String stepAudioLoaded = 'Audio loaded';
  static const String stepFeatures    = 'Features extracted';
  static const String stepClassifier  = 'Running classifier...';

  // ── Result ───────────────────────────────────────────────────────────────
  static const String scanResult      = 'Scan Result';
  static const String possibleIssue   = 'Possible Issue';
  static const String normalResult    = 'All Clear';
  static const String criticalResult  = 'Critical Issue';
  static const String confidence      = 'Confidence';
  static const String waveformSnapshot= 'Waveform snapshot';
  static const String whatItMeans     = 'What this means';
  static const String recommendedAct  = 'Recommended actions';
  static const String saveReport      = 'Save Report';
  static const String share           = 'Share';

  // ── History ──────────────────────────────────────────────────────────────
  static const String scanHistory     = 'Scan History';
  static const String tapToViewDetail = 'Tap any scan to view full report';
  static const String noHistory       = 'No scans yet.\nTap the mic to get started.';

  // ── Status labels ─────────────────────────────────────────────────────────
  static const String statusNormal   = 'Normal';
  static const String statusIssue    = 'Issue';
  static const String statusCritical = 'Critical';
  static const String statusPending  = 'Pending';

  // ── Errors ───────────────────────────────────────────────────────────────
  static const String errorGeneric   = 'Something went wrong. Please try again.';
  static const String errorNoMic     = 'Microphone permission is required.';
  static const String errorFileTooLarge = 'File is too large. Max 50 MB.';
  static const String errorUnsupportedFile = 'Unsupported file type. Use .wav, .m4a or .mp3.';
}
