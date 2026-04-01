import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle _base({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  // ── Headings ───────────────────────────────────────────────────────────────
  static TextStyle h1(BuildContext context) => _base(
        size: 28,
        weight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle h2(BuildContext context) => _base(
        size: 22,
        weight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle h3(BuildContext context) => _base(
        size: 18,
        weight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
      );

  // ── Body ───────────────────────────────────────────────────────────────────
  static TextStyle bodyLarge(BuildContext context) => _base(
        size: 16,
        weight: FontWeight.w400,
        color: Theme.of(context).colorScheme.onSurface,
        height: 1.5,
      );

  static TextStyle bodyMedium(BuildContext context) => _base(
        size: 14,
        weight: FontWeight.w400,
        color: Theme.of(context).colorScheme.onSurface,
        height: 1.4,
      );

  static TextStyle bodySmall(BuildContext context) => _base(
        size: 12,
        weight: FontWeight.w400,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        height: 1.3,
      );

  // ── Labels ─────────────────────────────────────────────────────────────────
  static TextStyle labelLarge(BuildContext context) => _base(
        size: 16,
        weight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle labelMedium(BuildContext context) => _base(
        size: 14,
        weight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle labelSmall(BuildContext context) => _base(
        size: 12,
        weight: FontWeight.w500,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        letterSpacing: 0.5,
      );

  // ── Utility ────────────────────────────────────────────────────────────────
  static TextStyle caption(BuildContext context) => _base(
        size: 11,
        weight: FontWeight.w400,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );

  static TextStyle button() => _base(
        size: 16,
        weight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.3,
      );

  // ── Static (no context) ────────────────────────────────────────────────────
  static TextStyle get staticBody => _base(size: 14);
  static TextStyle get staticCaption => _base(size: 12, color: AppColors.darkTextSecondary);
}
