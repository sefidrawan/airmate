import '../models/weather_data.dart';
import '../models/diary_entry.dart';
import 'package:flutter/material.dart';

enum InsightType { advice, info, success }

class SmartInsight {
  final String title;
  final String message;
  final InsightType type;
  final IconData icon;

  SmartInsight({
    required this.title,
    required this.message,
    required this.type,
    required this.icon,
  });
}

class HealthIntelligenceService {
  static final HealthIntelligenceService _instance = HealthIntelligenceService._internal();
  factory HealthIntelligenceService() => _instance;
  HealthIntelligenceService._internal();

  SmartInsight analyze({
    required WeatherData? weather,
    required List<DiaryEntry> entries,
  }) {
    if (weather == null) {
      return SmartInsight(title: "Lade Analyse...", message: "", type: InsightType.info, icon: Icons.sync);
    }

    final now = DateTime.now();

    // Wir holen uns die Daten der letzten 7 Tage für die Trend-Analyse
    final recentEntries = entries.where((e) => e.date.isAfter(now.subtract(const Duration(days: 7)))).toList();
    // Sortieren: Neueste zuerst für aktuelle Relevanz
    recentEntries.sort((a, b) => b.date.compareTo(a.date));

    // ---------------------------------------------------------
    // 1. KÖRPER-DATEN & SYMPTOME (Höchste Priorität)
    // Das ist die individuelle Ebene: Wie geht es DIR?
    // ---------------------------------------------------------

    // A) Akute Atemnot oder schwere Symptome (Letzte 24h)
    // Wir suchen explizit nach Warnsignalen im Text des Nutzers
    bool hasDyspnea = recentEntries
        .where((e) => e.date.isAfter(now.subtract(const Duration(hours: 24))))
        .any((e) => e.title.toLowerCase().contains("atemnot") ||
        e.title.toLowerCase().contains("luftnot") ||
        e.title.contains("Notfall"));

    if (hasDyspnea) {
      return SmartInsight(
        title: "Achtung: Deine Symptome",
        message: "Du hast in den letzten 24h Atemnot oder Notfallmedikamente dokumentiert. Vermeide heute körperliche Anstrengung und achte auf deinen Peak-Flow.",
        type: InsightType.advice,
        icon: Icons.warning_amber_rounded,
      );
    }

    // B) Nächtliches Asthma (Medizinisch relevanter Indikator für schlechte Kontrolle)
    bool hasNightSymptoms = recentEntries.any((e) {
      bool isNight = e.date.hour >= 22 || e.date.hour <= 5;
      return isNight && (e.type == EntryType.symptom || e.title.contains("Notfall"));
    });

    if (hasNightSymptoms) {
      return SmartInsight(
        title: "Nächtliche Beschwerden",
        message: "Deine Einträge zeigen Symptome in der Nacht. Das deutet oft auf eine instabile Asthma-Einstellung hin. Besprich dies bei Gelegenheit mit deinem Arzt.",
        type: InsightType.info,
        icon: Icons.bedtime,
      );
    }

    // C) Peak-Flow Abfall (Objektive Messwerte)
    final peakFlows = recentEntries.where((e) => e.type == EntryType.peakFlow).toList();
    if (peakFlows.length >= 2) {
      int valCurrent = _parseValue(peakFlows[0].title);
      int valPrev = _parseValue(peakFlows[1].title);

      // Wenn der Wert um mehr als 15% gefallen ist
      if (valCurrent > 0 && valPrev > 0 && valCurrent < (valPrev * 0.85)) {
        return SmartInsight(
          title: "Abfallender Peak-Flow",
          message: "Dein Wert ist im Vergleich zum letzten Eintrag deutlich gesunken ($valPrev → $valCurrent). Prüfe deinen Asthma-Plan.",
          type: InsightType.advice,
          icon: Icons.trending_down,
        );
      }
    }

    // ---------------------------------------------------------
    // 2. WETTER & KONTEXT (Kombination aus Umwelt + Historie)
    // Hier prüfen wir: "Ist es so wie damals, als es dir schlecht ging?"
    // ---------------------------------------------------------

    // D) Kälte-Empfindlichkeit (Personalisierte Warnung)
    bool isColdToday = weather.temp < 5.0;
    if (isColdToday) {
      // Wir prüfen: Hatte der User in der Vergangenheit bei Kälte (Wintermonate) Symptome?
      if (_hasHistoryOfWinterSymptoms(entries)) {
        return SmartInsight(
          title: "Kälte-Schutz",
          message: "Es ist kalt (${weather.temp.toStringAsFixed(1)}°C). Da du laut Tagebuch im Winter öfter Beschwerden hast: Schal vor den Mund!",
          type: InsightType.advice,
          icon: Icons.ac_unit,
        );
      } else {
        // Allgemeine Info für alle Asthmatiker (Medizinischer Standard)
        return SmartInsight(
          title: "Kalte Luft",
          message: "Kälte kann die Bronchien reizen. Atme durch die Nase, um die Luft anzuwärmen.",
          type: InsightType.info,
          icon: Icons.wind_power,
        );
      }
    }

    // E) Gewitter-Asthma (Spezifisches Phänomen)
    bool isStormy = [95, 96, 99].contains(weather.weatherCode);
    bool anyPollen = (weather.pollenGraeser > 20 || weather.pollenBirke > 20);
    if (isStormy && anyPollen) {
      return SmartInsight(
        title: "Gewitter-Asthma Risiko",
        message: "Sturm kann Pollen zerkleinern, die dann tief in die Lunge eindringen. Bleib bei geschlossenen Fenstern drinnen.",
        type: InsightType.advice,
        icon: Icons.thunderstorm,
      );
    }

    // ---------------------------------------------------------
    // 3. POLLEN (Spezifische Allergen-Vermeidung)
    // Medizinische Basis: Karenz (Vermeidung)
    // ---------------------------------------------------------

    // Gräser (Häufigstes Allergen)
    if (weather.pollenGraeser >= 15) { // Gelber Bereich
      return SmartInsight(
        title: "Gräser-Belastung",
        message: "Gräserpollen fliegen heute verstärkt. Eine Sonnenbrille (eng anliegend) hilft medizinisch nachweisbar, den Kontakt mit den Augen zu reduzieren.",
        type: InsightType.advice,
        icon: Icons.grass,
      );
    }

    // Bäume
    if (weather.pollenBirke >= 15 || weather.pollenErle >= 15) {
      return SmartInsight(
        title: "Baum-Pollen aktiv",
        message: "Die Belastung durch Bäume ist erhöht. Wasche abends deine Haare, um die Pollen nicht ins Bett zu tragen (Karenzmaßnahme).",
        type: InsightType.advice,
        icon: Icons.nature,
      );
    }

    // Luftqualität (WHO Grenzwerte beachten)
    if (weather.aqi > 70 || weather.feinstaub > 35) {
      return SmartInsight(
        title: "Hohe Luftbelastung",
        message: "Feinstaub und Ozon können Entzündungen fördern. Verlege Sport heute lieber nach drinnen.",
        type: InsightType.info,
        icon: Icons.location_city,
      );
    }

    // ---------------------------------------------------------
    // 4. POSITIVES FEEDBACK (Psychologische Stärkung)
    // Nur wenn wirklich KEINE negativen Faktoren vorliegen
    // ---------------------------------------------------------
    return SmartInsight(
      title: "Stabile Phase",
      message: "Deine Werte sind stabil und keine Symptome in den letzten Tagen. Ein guter Tag für Bewegung!",
      type: InsightType.success,
      icon: Icons.check_circle_outline,
    );
  }

  // --- HELPER METHODEN ---

  int _parseValue(String input) {
    return int.tryParse(input.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  /// Prüft die Historie des Nutzers auf Muster
  bool _hasHistoryOfWinterSymptoms(List<DiaryEntry> allEntries) {
    if (allEntries.isEmpty) return false;
    int winterSymptoms = 0;
    for (var entry in allEntries) {
      // Wir zählen Symptome in den Monaten Oktober (10) bis März (3)
      bool isWinterMonth = entry.date.month >= 10 || entry.date.month <= 3;
      bool isSymptom = entry.type == EntryType.symptom || entry.title.contains("Notfall");

      if (isWinterMonth && isSymptom) {
        winterSymptoms++;
      }
    }
    // Wenn mehr als 2 Einträge im Winter waren, gehen wir von einer Empfindlichkeit aus
    return winterSymptoms >= 2;
  }
}