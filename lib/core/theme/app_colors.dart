import 'package:flutter/material.dart';

/// Colors for the Industrial Precision System (see DESIGN.md).
///
/// Most names map 1:1 to DESIGN.md's YAML color tokens. Two deliberate
/// departures from a literal YAML reading, per the prose sections:
///  - `primary` is Deep Navy Slate (DESIGN.md "Colors" section), NOT the
///    literal `primary: '#000000'` token — Navy Slate is what's actually
///    used for structural elements and the secondary/outlined button.
///  - `actionBlue` is a new token for Industrial Blue (#0284C7), the exact
///    hex the "Components" section specifies for primary button fills —
///    this is the accent color, distinct from the Material `primary` role.
class AppColors {
  AppColors._();

  // --- Backgrounds / surfaces ---
  static const Color background = Color(0xFFF8FAFC); // Elevation: Level 0
  static const Color surface = Color(0xFFF8F9FF);
  static const Color surfaceDim = Color(0xFFCBDBF5);
  static const Color surfaceBright = Color(0xFFF8F9FF);
  static const Color surfaceContainerLowest = Color(
    0xFFFFFFFF,
  ); // Level 1 card fill
  static const Color surfaceContainerLow = Color(0xFFEFF4FF);
  static const Color surfaceContainer = Color(0xFFE5EEFF);
  static const Color surfaceContainerHigh = Color(0xFFDCE9FF);
  static const Color surfaceContainerHighest = Color(0xFFD3E4FE);

  // Elevation section's explicit Level 1 card border (distinct from outlineVariant).
  static const Color cardBorder = Color(0xFFE2E8F0);

  // --- Text ---
  static const Color onSurface = Color(0xFF0B1C30);
  static const Color onSurfaceVariant = Color(0xFF45464D);
  static const Color inverseSurface = Color(0xFF213145);
  static const Color inverseOnSurface = Color(0xFFEAF1FF);

  // --- Outline ---
  static const Color outline = Color(0xFF76777D);
  static const Color outlineVariant = Color(0xFFC6C6CD);
  static const Color surfaceTint = Color(0xFF565E74);

  // --- Primary (Deep Navy Slate — structural, secondary/outline buttons) ---
  static const Color primary = Color(0xFF0B1C30);
  static const Color onPrimary = Colors.white;
  static const Color primaryContainer = Color(0xFF131B2E);
  static const Color onPrimaryContainer = Color(0xFF7C839B);
  static const Color inversePrimary = Color(0xFFBEC6E0);

  // --- Accent (Industrial Blue — primary actions, focus rings) ---
  static const Color actionBlue = Color(
    0xFF0284C7,
  ); // Components: button fill, exact hex
  static const Color secondary = Color(0xFF006398);
  static const Color onSecondary = Colors.white;
  static const Color secondaryContainer = Color(0xFF5BB8FE);
  static const Color onSecondaryContainer = Color(0xFF00476E);

  // --- Tertiary ---
  static const Color tertiary = Color(0xFF000000);
  static const Color onTertiary = Colors.white;

  // --- Error (Material form-validation role) ---
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Colors.white;
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // --- Domain semantic states (Components: Pass / Warning / Defect) ---
  // Defect uses the exact hex called out in Components, distinct from the
  // generic Material `error` above — inspection-state red vs. form-error red.
  static const Color pass = Color(0xFF16A34A);
  static const Color passContainer = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color defect = Color(0xFFDC2626);
  static const Color defectContainer = Color(0xFFFFDAD6);

  // Level 2 (drag/modal) shadow per Elevation section: #0F172A @ 8%.
  static const Color overlayShadow = Color(0x140F172A);
}
