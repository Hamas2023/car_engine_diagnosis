import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand purples ────────────────────────────────────────────────────────
  static const Color primary        = Color(0xFF7C3AED); // main purple
  static const Color primaryLight   = Color(0xFFA78BFA); // lighter purple
  static const Color primaryDark    = Color(0xFF5B21B6); // deeper purple
  static const Color primarySurface = Color(0xFF1E1040); // purple tinted bg

  // ── Background layers ────────────────────────────────────────────────────
  static const Color background     = Color(0xFF000000); // pure black (splash/home)
  static const Color surface        = Color(0xFF0A0A0A); // screen surface
  static const Color surfaceElevated= Color(0xFF141414); // cards / elevated
  static const Color divider        = Color(0xFF222222); // divider lines

  // ── Text ────────────────────────────────────────────────────────────────
  static const Color textPrimary    = Color(0xFFFFFFFF);
  static const Color textSecondary  = Color(0xFF888888);
  static const Color textHint       = Color(0xFF555555);

  // ── Status — normal ──────────────────────────────────────────────────────
  static const Color normalGreen    = Color(0xFF4ADE80);
  static const Color normalBg       = Color(0xFF0D2D1A);

  // ── Status — warning ────────────────────────────────────────────────────
  static const Color warningAmber   = Color(0xFFFBBF24);
  static const Color warningBg      = Color(0xFF2D1A00);

  // ── Status — critical ───────────────────────────────────────────────────
  static const Color criticalRed    = Color(0xFFF87171);
  static const Color criticalBg     = Color(0xFF2D0000);

  // ── Recording indicator ──────────────────────────────────────────────────
  static const Color recordRed      = Color(0xFFEF4444);

  // ── Waveform ─────────────────────────────────────────────────────────────
  static const Color waveformActive = Color(0xFF7C3AED);
  static const Color waveformDim    = Color(0xFF333333);
  static const Color waveformPeak   = Color(0xFFFBBF24); // highlighted anomaly
}
