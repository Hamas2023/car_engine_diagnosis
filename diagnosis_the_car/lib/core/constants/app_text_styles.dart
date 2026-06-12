import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // ── Display ──────────────────────────────────────────────────────────────
  static const TextStyle brandName = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 2.0,
  );

  static const TextStyle brandTagline = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppColors.primary,
    letterSpacing: 4.0,
  );

  // ── Headings ─────────────────────────────────────────────────────────────
  static const TextStyle headingLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  // ── Body ────────────────────────────────────────────────────────────────
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  // ── Labels ───────────────────────────────────────────────────────────────
  static const TextStyle labelMedium = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle labelHint = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
  );

  // ── Timer (recording screen) ─────────────────────────────────────────────
  static const TextStyle timer = TextStyle(
    fontSize: 42,
    fontWeight: FontWeight.w300,
    color: AppColors.textPrimary,
    letterSpacing: 2.0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ── Confidence percentage ────────────────────────────────────────────────
  static const TextStyle confidence = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryLight,
  );

  // ── Badge text ───────────────────────────────────────────────────────────
  static const TextStyle badge = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
  );

  // ── Nav back button ──────────────────────────────────────────────────────
  static const TextStyle backButton = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.primaryLight,
  );

  // ── Status label (recording indicator) ──────────────────────────────────
  static const TextStyle recordingStatus = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.recordRed,
    letterSpacing: 0.5,
  );

  // ── Section label ────────────────────────────────────────────────────────
  static const TextStyle sectionLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryLight,
  );

  // ── History date ─────────────────────────────────────────────────────────
  static const TextStyle historyDate = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
  );
}
