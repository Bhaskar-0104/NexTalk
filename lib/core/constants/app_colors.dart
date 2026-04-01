import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color brandBlue = Color(0xFF4F6EF7);
  static const Color brandPink = Color(0xFFFF4D67);
  static const Color onlineGreen = Color(0xFF4CD964);

  // ── Dark Theme ─────────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0F0F0F);
  static const Color darkSurface = Color(0xFF1A1A1A);
  static const Color darkCard = Color(0xFF252525);
  static const Color darkInputFill = Color(0xFF2A2A2A);
  static const Color darkDivider = Color(0xFF2E2E2E);

  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF8A8A8E);
  static const Color darkTextHint = Color(0xFF555558);

  // ── Light Theme ────────────────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF5F5F5);
  static const Color lightCard = Color(0xFFEFEFF4);
  static const Color lightInputFill = Color(0xFFEEEEEE);
  static const Color lightDivider = Color(0xFFE0E0E0);

  static const Color lightTextPrimary = Color(0xFF0F0F0F);
  static const Color lightTextSecondary = Color(0xFF6E6E73);
  static const Color lightTextHint = Color(0xFFAEAEB2);

  // ── Semantic ───────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFFF3B30);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);

  // ── Message Bubbles ────────────────────────────────────────────────────────
  static const Color sentBubble = brandBlue;
  static const Color sentBubbleText = Color(0xFFFFFFFF);
  static const Color receivedBubbleDark = darkCard;
  static const Color receivedBubbleLight = lightCard;
}
