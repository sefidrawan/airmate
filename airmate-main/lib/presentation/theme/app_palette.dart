import 'package:flutter/material.dart';

class AppPalette {
  // --- BASIS FARBEN ---
  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color textInverse;

  // --- STATUS FARBEN ---
  final Color statusGood;
  final Color statusWarning;
  final Color statusDanger;

  // --- DASHBOARD VERLÄUFE ---
  final Color riskLowStart;
  final Color riskLowEnd;
  final Color riskMidStart;
  final Color riskMidEnd;
  final Color riskHighStart;
  final Color riskHighEnd;

  const AppPalette({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textInverse,
    required this.statusGood,
    required this.statusWarning,
    required this.statusDanger,
    required this.riskLowStart,
    required this.riskLowEnd,
    required this.riskMidStart,
    required this.riskMidEnd,
    required this.riskHighStart,
    required this.riskHighEnd,
  });

  // WICHTIG: Das ist der Alias, den der ThemeService sucht
  static AppPalette get standard => AppPalette.light();

  // 1. STANDARD (Light Mode)
  factory AppPalette.light() {
    return const AppPalette(
      primary: Color(0xFF4A90E2),
      secondary: Color(0xFF50E3C2),
      background: Color(0xFFF5F7FA),
      surface: Colors.white,
      textPrimary: Color(0xFF2C3E50),
      textSecondary: Color(0xFF7F8C8D),
      textInverse: Colors.white,
      statusGood: Color(0xFF66BB6A),
      statusWarning: Color(0xFFFFA726),
      statusDanger: Color(0xFFEF5350),
      riskLowStart: Color(0xFF4A90E2), riskLowEnd: Color(0xFF64B5F6),
      riskMidStart: Color(0xFFFFB74D), riskMidEnd: Color(0xFFF57C00),
      riskHighStart: Color(0xFFE53935), riskHighEnd: Color(0xFFC62828),
    );
  }

  // 2. DARK MODE
  factory AppPalette.dark() {
    return const AppPalette(
      primary: Color(0xFF90CAF9),
      secondary: Color(0xFF69F0AE),
      background: Color(0xFF121212),
      surface: Color(0xFF1E1E1E),
      textPrimary: Color(0xFFFFFFFF),
      textSecondary: Color(0xFFB0BEC5),
      textInverse: Colors.white,
      statusGood: Color(0xFF81C784),
      statusWarning: Color(0xFFFFB74D),
      statusDanger: Color(0xFFE57373),
      riskLowStart: Color(0xFF1565C0), riskLowEnd: Color(0xFF42A5F5),
      riskMidStart: Color(0xFFE65100), riskMidEnd: Color(0xFFFB8C00),
      riskHighStart: Color(0xFFB71C1C), riskHighEnd: Color(0xFFE53935),
    );
  }

  // 3. ROT-GRÜN BLINDHEIT
  factory AppPalette.redGreenBlind() {
    return const AppPalette(
      primary: Color(0xFF0072B2),
      secondary: Color(0xFF56B4E9),
      background: Color(0xFFF0F0F0),
      surface: Colors.white,
      textPrimary: Colors.black,
      textSecondary: Color(0xFF424242),
      textInverse: Colors.white,
      statusGood: Color(0xFF009E73),
      statusWarning: Color(0xFFD55E00),
      statusDanger: Color(0xFF001F3F),
      riskLowStart: Color(0xFF0072B2), riskLowEnd: Color(0xFF56B4E9),
      riskMidStart: Color(0xFFE69F00), riskMidEnd: Color(0xFFD55E00),
      riskHighStart: Color(0xFF404040), riskHighEnd: Color(0xFF000000),
    );
  }

  // 4. BLAU-GELB BLINDHEIT
  factory AppPalette.blueYellowBlind() {
    return const AppPalette(
      primary: Color(0xFF004D40),
      secondary: Color(0xFF009688),
      background: Color(0xFFFAFAFA),
      surface: Colors.white,
      textPrimary: Colors.black87,
      textSecondary: Colors.black54,
      textInverse: Colors.white,
      statusGood: Color(0xFFA8DADC),
      statusWarning: Color(0xFFFFC0CB),
      statusDanger: Color(0xFFD32F2F),
      riskLowStart: Color(0xFF009688), riskLowEnd: Color(0xFF4DB6AC),
      riskMidStart: Color(0xFFE91E63), riskMidEnd: Color(0xFFF06292),
      riskHighStart: Color(0xFFB71C1C), riskHighEnd: Color(0xFFD32F2F),
    );
  }

  // 5. MONOCHROM
  factory AppPalette.achromatopsia() {
    return const AppPalette(
      primary: Color(0xFF616161),
      secondary: Color(0xFF9E9E9E),
      background: Color(0xFFEEEEEE),
      surface: Colors.white,
      textPrimary: Colors.black,
      textSecondary: Color(0xFF616161),
      textInverse: Colors.white,
      statusGood: Color(0xFFBDBDBD),
      statusWarning: Color(0xFF616161),
      statusDanger: Color(0xFF212121),
      riskLowStart: Color(0xFF9E9E9E), riskLowEnd: Color(0xFFBDBDBD),
      riskMidStart: Color(0xFF616161), riskMidEnd: Color(0xFF757575),
      riskHighStart: Color(0xFF000000), riskHighEnd: Color(0xFF212121),
    );
  }
  // 6. MIDNIGHT (Modernes, tiefes Blau - "Tech Look")
  factory AppPalette.midnight() {
    return const AppPalette(
      primary: Color(0xFF6C63FF),      // Modernes Indigo-Lila
      secondary: Color(0xFF00E5FF),    // Cyber-Cyan
      background: Color(0xFF0F172A),   // Sehr dunkles Blau-Grau (Slate 900)
      surface: Color(0xFF1E293B),      // Helleres Slate (Slate 800)
      textPrimary: Color(0xFFF8FAFC),  // Fast Weiß
      textSecondary: Color(0xFF94A3B8),// Kühles Grau
      textInverse: Colors.white,

      // Status müssen auf dunklem Grund leuchten
      statusGood: Color(0xFF4ADE80),   // Neon Grün
      statusWarning: Color(0xFFFACC15),// Helles Gelb
      statusDanger: Color(0xFFF87171), // Soft Rot

      // Verläufe (Dunkel & Intensiv)
      riskLowStart: Color(0xFF6C63FF), riskLowEnd: Color(0xFF3F3D56),
      riskMidStart: Color(0xFFFB8C00), riskMidEnd: Color(0xFFE65100),
      riskHighStart: Color(0xFFEF5350), riskHighEnd: Color(0xFFB71C1C),
    );
  }

  // 7. PINK / ROSE (Freundlich & Sanft)
  factory AppPalette.pink() {
    return const AppPalette(
      primary: Color(0xFFEC407A),      // Sattes Pink
      secondary: Color(0xFFF48FB1),    // Helles Pink
      background: Color(0xFFFCE4EC),   // Sehr helles Rosa-Weiß
      surface: Colors.white,
      textPrimary: Color(0xFF880E4F),  // Dunkles Weinrot (statt Schwarz)
      textSecondary: Color(0xFFBA68C8),// Lila-Grau
      textInverse: Colors.white,

      // Status (angepasst, damit es nicht beißt)
      statusGood: Color(0xFF66BB6A),
      statusWarning: Color(0xFFFFA726),
      statusDanger: Color(0xFFD81B60), // Eher Beere als Rot

      // Verläufe (Weich & Pastel)
      riskLowStart: Color(0xFFF48FB1), riskLowEnd: Color(0xFFF06292),
      riskMidStart: Color(0xFFFFB74D), riskMidEnd: Color(0xFFFFCC80),
      riskHighStart: Color(0xFFD81B60), riskHighEnd: Color(0xFFAD1457),
    );
  }
  // 8. FOREST (Natur & Frische - Passt super zu Asthma/Luft)
  factory AppPalette.forest() {
    return const AppPalette(
      primary: Color(0xFF2E7D32),      // Waldgrün
      secondary: Color(0xFF81C784),    // Helles Blattgrün
      background: Color(0xFFF1F8E9),   // Sehr helles Grün-Weiß
      surface: Colors.white,
      textPrimary: Color(0xFF1B5E20),  // Dunkles Tannengrün
      textSecondary: Color(0xFF558B2F),// Olivgrün
      textInverse: Colors.white,

      statusGood: Color(0xFF388E3C),
      statusWarning: Color(0xFFFDD835),
      statusDanger: Color(0xFFD32F2F),

      riskLowStart: Color(0xFF4CAF50), riskLowEnd: Color(0xFF81C784),
      riskMidStart: Color(0xFFFFA000), riskMidEnd: Color(0xFFFFCA28),
      riskHighStart: Color(0xFFC62828), riskHighEnd: Color(0xFFE53935),
    );
  }
}