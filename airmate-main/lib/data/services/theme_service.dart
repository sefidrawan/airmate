import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../presentation/theme/app_palette.dart';

// 1. ENUM ERWEITERN (Hier fügst du die Namen hinzu)
enum ColorBlindnessType {
  none,
  dark,
  redGreen,
  blueYellow,
  achromatopsia,
  midnight, // Neu
  pink,     // Neu
  forest    // Neu
}

class ThemeService {
  static final ThemeService _instance = ThemeService._internal();
  factory ThemeService() => _instance;

  ThemeService._internal() {
    loadTheme();
  }

  // Notifier für die UI (Das "Radio")
  final ValueNotifier<AppPalette> paletteNotifier = ValueNotifier(AppPalette.light());

  ColorBlindnessType _currentType = ColorBlindnessType.none;
  ColorBlindnessType get currentType => _currentType;

  // Shortcuts für einfachen Zugriff (z.B. ThemeService().colors.primary)
  AppPalette get colors => paletteNotifier.value;

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final loadedIndex = prefs.getInt('selected_theme_index') ?? 0;

    // Sicherstellen, dass der Index gültig ist (falls wir neue Themes hinzufügen)
    if (loadedIndex < ColorBlindnessType.values.length) {
      setType(ColorBlindnessType.values[loadedIndex], save: false);
    }
  }

  Future<void> setType(ColorBlindnessType type, {bool save = true}) async {
    _currentType = type;

    // 2. SWITCH-CASE ANPASSEN (Hier verbindest du Enum mit Palette)
    switch (type) {
      case ColorBlindnessType.none:
        paletteNotifier.value = AppPalette.light();
        break;
      case ColorBlindnessType.dark:
        paletteNotifier.value = AppPalette.dark();
        break;
      case ColorBlindnessType.redGreen:
        paletteNotifier.value = AppPalette.redGreenBlind();
        break;
      case ColorBlindnessType.blueYellow:
        paletteNotifier.value = AppPalette.blueYellowBlind();
        break;
      case ColorBlindnessType.achromatopsia:
        paletteNotifier.value = AppPalette.achromatopsia();
        break;
    // --- NEUE THEMES ---
      case ColorBlindnessType.midnight:
        paletteNotifier.value = AppPalette.midnight();
        break;
      case ColorBlindnessType.pink:
        paletteNotifier.value = AppPalette.pink();
        break;
      case ColorBlindnessType.forest:
        paletteNotifier.value = AppPalette.forest();
        break;
    }

    if (save) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('selected_theme_index', type.index);
    }
  }
}