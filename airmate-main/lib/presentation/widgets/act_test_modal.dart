import 'package:flutter/material.dart';
import '../../data/services/theme_service.dart';
import '../theme/app_palette.dart';
import '../theme/app_dimens.dart';

class ActTestModal extends StatefulWidget {
  final Function(int score, String result, Color color) onSave;

  const ActTestModal({super.key, required this.onSave});

  @override
  State<ActTestModal> createState() => _ActTestModalState();
}

class _ActTestModalState extends State<ActTestModal> {
  int _currentStep = 0;
  final Map<int, int> _answers = {};

  final List<String> _questions = [
    "Wie oft hat dich dein Asthma in den letzten 4 Wochen bei der Arbeit, in der Schule oder zu Hause behindert?",
    "Wie oft hast du in den letzten 4 Wochen Atemnot gehabt?",
    "Wie oft bist du in den letzten 4 Wochen nachts wegen Asthma wach geworden?",
    "Wie oft hast du in den letzten 4 Wochen dein Notfallspray benutzt?",
    "Wie gut hattest du dein Asthma in den letzten 4 Wochen unter Kontrolle?"
  ];

  final List<List<String>> _options = [
    ["Immer", "Meistens", "Manchmal", "Selten", "Nie"], // 1 bis 5 Punkte
    ["Mehr als 1x täglich", "1x täglich", "3-6x pro Woche", "1-2x pro Woche", "Nie"],
    ["4x oder öfter pro Woche", "2-3x pro Woche", "1x pro Woche", "1-2x im Monat", "Nie"],
    ["3x oder öfter täglich", "1-2x täglich", "2-3x pro Woche", "1x pro Woche oder weniger", "Nie"],
    ["Überhaupt nicht", "Schlecht", "Mäßig", "Gut", "Vollständig"],
  ];

  void _selectAnswer(int score) {
    _answers[_currentStep] = score;
    if (_currentStep < 4) {
      setState(() => _currentStep++);
    } else {
      _finishTest();
    }
  }

  void _finishTest() {
    int totalScore = _answers.values.fold(0, (sum, val) => sum + val);
    String resultText;
    Color resultColor;
    // Da wir hier noch kein Context für ThemeService().colors haben, nutzen wir Standard-Logik
    // Aber wir holen uns die Palette gleich im Build.
    final colors = ThemeService().colors;

    if (totalScore >= 25) {
      resultText = "Volle Kontrolle";
      resultColor = colors.statusGood;
    } else if (totalScore >= 20) {
      resultText = "Gute Kontrolle";
      resultColor = colors.statusWarning; // oder ein helles Grün
    } else {
      resultText = "Unzureichende Kontrolle";
      resultColor = colors.statusDanger;
    }

    Navigator.pop(context);
    widget.onSave(totalScore, resultText, resultColor);
  }

  @override
  Widget build(BuildContext context) {
    // 1. Theme laden!
    final colors = ThemeService().colors;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(AppDimens.p24),
      decoration: BoxDecoration(
        color: colors.surface, // Nutzt jetzt Surface Farbe (Dunkel/Pink/Weiß)
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Center(
            child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: colors.textSecondary.withOpacity(0.3), borderRadius: BorderRadius.circular(2))
            ),
          ),
          const SizedBox(height: AppDimens.p24),

          Text(
            "Frage ${_currentStep + 1} von 5",
            style: TextStyle(color: colors.textSecondary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppDimens.p12),

          Text(
            _questions[_currentStep],
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary // Passt sich an
            ),
          ),

          const SizedBox(height: AppDimens.p32),

          // Antworten
          Expanded(
            child: ListView.separated(
              itemCount: 5,
              separatorBuilder: (c, i) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                // ACT Logik: Index 0 = 1 Punkt, Index 4 = 5 Punkte
                int score = index + 1;

                return GestureDetector(
                  onTap: () => _selectAnswer(score),
                  child: Container(
                    padding: const EdgeInsets.all(AppDimens.p20),
                    decoration: BoxDecoration(
                      color: colors.background, // Hintergrund der Antwort-Box
                      borderRadius: BorderRadius.circular(AppDimens.buttonBorderRadius),
                      border: Border.all(color: colors.primary.withOpacity(0.3), width: 1),
                    ),
                    child: Row(
                      children: [
                        // Kreis mit Nummer/Buchstabe
                        Container(
                          width: 24, height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.primary),
                          ),
                          child: Center(
                            child: Container(
                              width: 12, height: 12,
                              decoration: BoxDecoration(
                                color: colors.primary.withOpacity(0.2), // Füllung
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            _options[_currentStep][index],
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary // Textfarbe
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}