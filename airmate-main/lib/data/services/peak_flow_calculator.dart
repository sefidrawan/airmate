enum PeakFlowZone { green, yellow, red }

class PeakFlowCalculator {

  /// Berechnet den "Soll-Wert" (Predicted PEF) in L/min.
  /// Basierend auf Standard-Formeln (angepasst für Erwachsene).
  static int calculatePredictedValue({
    required int age,
    required int heightCm,
    required String gender, // 'male' oder 'female'
  }) {
    // Sicherheits-Fallback
    if (heightCm <= 0 || age <= 0) return 500;

    double predicted = 0.0;

    if (gender == 'male') {
      // Männer: ((Größe - 100) * 5) + 175 - (Alter * 2.5)
      predicted = ((heightCm - 100) * 5) + 175 - (age * 2.5);
    } else {
      // Frauen: ((Größe - 100) * 4) + 125 - (Alter * 2.0)
      predicted = ((heightCm - 100) * 4) + 125 - (age * 2.0);
    }

    return predicted.round();
  }

  /// Bestimmt die Ampel-Zone
  static PeakFlowZone evaluate(int measuredValue, int predictedValue) {
    if (predictedValue == 0) return PeakFlowZone.green;

    double percentage = (measuredValue / predictedValue) * 100;

    if (percentage >= 80) {
      return PeakFlowZone.green; // > 80%
    } else if (percentage >= 50) {
      return PeakFlowZone.yellow; // 50-80%
    } else {
      return PeakFlowZone.red; // < 50%
    }
  }

  /// Text für die UI
  static String getZoneText(PeakFlowZone zone) {
    switch (zone) {
      case PeakFlowZone.green: return "Gut (Grüner Bereich)";
      case PeakFlowZone.yellow: return "Vorsicht (Gelber Bereich)";
      case PeakFlowZone.red: return "Gefahr (Roter Bereich)";
    }
  }
}