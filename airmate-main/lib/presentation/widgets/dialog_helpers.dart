import 'package:flutter/material.dart';
import '../../data/services/theme_service.dart'; // Damit wir die Farben haben

class DialogHelpers {

  // 1. erweiterte Liste der Symptome
  static final List<String> symptomsList = [
    "Atemnot",
    "Husten",
    "Brustenge",
    "Verschleimung",
    "Giemen (Pfeifen)",
    "Hustenkrampf",
    "Nächtliches Erwachen",
    "Kurzatmigkeit bei Belastung"
  ];

  static final List<String> triggersList = [
    "Pollen", "Sport", "Kälte", "Stress", "Rauch", "Tierhaare", "Gerüche", "Infekt"
  ];

  // --- DER NEUE KOMPLEXE SYMPTOM-DIALOG ---
  static void showSymptomDialog(BuildContext context, Function(String title, String value, int severity) onSave) {
    final colors = ThemeService().colors;

    // Wir speichern die Stärke für jedes Symptom einzeln.
    // Wenn ein Symptom nicht in der Map ist, ist es nicht ausgewählt.
    Map<String, double> selectedSymptoms = {};
    List<String> selectedTriggers = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Wichtig, damit es hoch genug wird
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
            builder: (context, setModalState) {
              return Container(
                height: MediaQuery.of(context).size.height * 0.9, // Fast ganzer Bildschirm
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0), // Oben Padding
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    // Kleiner Griff oben
                    Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
                    const SizedBox(height: 20),

                    Text("Symptome & Details", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colors.textPrimary)),
                    const SizedBox(height: 4),
                    Text("Bewerte jedes Symptom einzeln.", style: TextStyle(color: colors.textSecondary, fontSize: 14)),
                    const SizedBox(height: 20),

                    // SCROLLBARER INHALT
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 80), // Platz für Tastatur & Button
                        children: [
                          // 1. SYMPTOME LISTE MIT SLIDERN
                          ...symptomsList.map((symptom) {
                            final isSelected = selectedSymptoms.containsKey(symptom);
                            final currentScore = selectedSymptoms[symptom] ?? 1.0; // Standard 1 wenn neu

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected ? colors.statusWarning.withOpacity(0.1) : colors.background,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: isSelected ? colors.statusWarning : Colors.transparent,
                                    width: 1.5
                                ),
                              ),
                              child: Column(
                                children: [
                                  // Zeile: Name + Checkbox
                                  Row(
                                    children: [
                                      // Kleines Icon je nach Symptom (Optional, hier generisch)
                                      Icon(
                                          isSelected ? Icons.check_circle : Icons.circle_outlined,
                                          color: isSelected ? colors.statusWarning : colors.textSecondary,
                                          size: 24
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                          child: Text(
                                              symptom,
                                              style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: isSelected ? colors.textPrimary : colors.textSecondary
                                              )
                                          )
                                      ),
                                      // Ein/Aus Schalter (Unsichtbarer riesiger Button über der ganzen Zeile wäre auch möglich)
                                      Switch(
                                        value: isSelected,
                                        activeColor: colors.statusWarning,
                                        onChanged: (val) {
                                          setModalState(() {
                                            if (val) {
                                              selectedSymptoms[symptom] = 3.0; // Startwert Mittel
                                            } else {
                                              selectedSymptoms.remove(symptom);
                                            }
                                          });
                                        },
                                      ),
                                    ],
                                  ),

                                  // Slider (Nur sichtbar wenn ausgewählt)
                                  if (isSelected) ...[
                                    const SizedBox(height: 8),
                                    const Divider(height: 24),
                                    Row(
                                      children: [
                                        Text("Leicht", style: TextStyle(fontSize: 12, color: colors.textSecondary)),
                                        Expanded(
                                          child: Slider(
                                            value: currentScore,
                                            min: 1, max: 10, divisions: 9,
                                            label: currentScore.toInt().toString(),
                                            activeColor: _getSeverityColor(currentScore, colors),
                                            onChanged: (val) {
                                              setModalState(() => selectedSymptoms[symptom] = val);
                                            },
                                          ),
                                        ),
                                        Text("Stark", style: TextStyle(fontSize: 12, color: colors.textSecondary)),
                                      ],
                                    ),
                                    Text(
                                        "Stärke: ${currentScore.toInt()} / 10",
                                        style: TextStyle(color: _getSeverityColor(currentScore, colors), fontWeight: FontWeight.bold)
                                    )
                                  ]
                                ],
                              ),
                            );
                          }).toList(),

                          const SizedBox(height: 24),

                          // 2. TRIGGER (Bleiben als Chips, da meist Ja/Nein)
                          Text("Mögliche Auslöser", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: colors.textPrimary)),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8, runSpacing: 8,
                            children: triggersList.map((trigger) {
                              final isSelected = selectedTriggers.contains(trigger);
                              return FilterChip(
                                label: Text(trigger),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setModalState(() {
                                    selected ? selectedTriggers.add(trigger) : selectedTriggers.remove(trigger);
                                  });
                                },
                                selectedColor: colors.primary.withOpacity(0.2),
                                checkmarkColor: colors.primary,
                                labelStyle: TextStyle(color: isSelected ? colors.primary : colors.textSecondary),
                                backgroundColor: colors.background,
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 80), // Platz unten
                        ],
                      ),
                    ),

                    // SPEICHERN BUTTON (Fixiert unten)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24, top: 10),
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 5
                          ),
                          onPressed: () {
                            if (selectedSymptoms.isNotEmpty) {
                              // Wir bauen einen schönen String für das Tagebuch
                              // Beispiel: "Husten (5), Atemnot (8)"
                              String summaryTitle = selectedSymptoms.entries
                                  .map((e) => "${e.key} (${e.value.toInt()})")
                                  .join(", ");

                              String details = "Intensität: ";
                              // Wir finden den höchsten Wert für die Farbe im Tagebuch
                              double maxSeverity = 0;
                              selectedSymptoms.forEach((key, value) {
                                if (value > maxSeverity) maxSeverity = value;
                              });

                              if (selectedTriggers.isNotEmpty) {
                                details += "\nAuslöser: ${selectedTriggers.join(', ')}";
                              }

                              onSave(summaryTitle, details, maxSeverity.toInt());
                            }
                            Navigator.pop(context);
                          },
                          child: const Text("Eintrag speichern", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    )
                  ],
                ),
              );
            }
        );
      },
    );
  }

  // --- PEAK FLOW DIALOG (Bleibt wie er ist, nur Farben angepasst) ---
  static void showPeakFlowDialog(BuildContext context, Function(int value, String zone, Color color) onSave) {
    final colors = ThemeService().colors;
    double flowValue = 450;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
            builder: (context, setDialogState) {
              Color zoneColor = colors.statusGood;
              String zoneText = "Gut (Grüner Bereich)";
              if (flowValue < 400) { zoneColor = colors.statusWarning; zoneText = "Achtung (Gelb)"; }
              if (flowValue < 250) { zoneColor = colors.statusDanger; zoneText = "Gefahr (Rot)"; }

              return AlertDialog(
                backgroundColor: colors.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: Row(children: [Icon(Icons.speed, color: zoneColor), const SizedBox(width: 10), Text("Peak Flow", style: TextStyle(color: colors.textPrimary))]),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("${flowValue.toInt()} L/min", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: zoneColor)),
                    Text(zoneText, style: TextStyle(color: zoneColor, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Slider(
                      value: flowValue, min: 0, max: 800, divisions: 80,
                      activeColor: zoneColor,
                      onChanged: (val) => setDialogState(() => flowValue = val),
                    ),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: Text("Abbrechen", style: TextStyle(color: colors.textSecondary))),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: zoneColor, foregroundColor: Colors.white),
                    onPressed: () { onSave(flowValue.toInt(), zoneText, zoneColor); Navigator.pop(context); },
                    child: const Text("Eintragen"),
                  )
                ],
              );
            }
        );
      },
    );
  }

  // Kleine Hilfsfunktion für die Farbe des Sliders
  static Color _getSeverityColor(double value, dynamic colors) {
    if (value <= 3) return colors.statusGood;
    if (value <= 7) return colors.statusWarning;
    return colors.statusDanger;
  }
}