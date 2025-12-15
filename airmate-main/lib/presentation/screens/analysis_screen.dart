import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../data/services/diary_service.dart';
import '../../data/models/diary_entry.dart';
import '../../data/services/theme_service.dart';
import '../theme/app_palette.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final DiaryService _diaryService = DiaryService();

  // Peak Flow Daten
  List<FlSpot> _peakFlowSpots = [];
  List<String> _peakFlowDates = []; // Speichert das Datum zu jedem Punkt
  double _minX = 0;
  double _maxX = 0;

  // Symptom Daten
  Map<String, int> _symptomStats = {};
  List<MapEntry<String, int>> _topSymptoms = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final entries = _diaryService.entriesNotifier.value;

    // --- 1. PEAK FLOW ANALYSE ---
    final peakFlowEntries = entries.where((e) => e.type == EntryType.peakFlow).toList();
    // Sortieren: Älteste zuerst (links) -> Neueste zuletzt (rechts)
    peakFlowEntries.sort((a, b) => a.date.compareTo(b.date));

    List<FlSpot> spots = [];
    List<String> dates = [];

    for (var i = 0; i < peakFlowEntries.length; i++) {
      final entry = peakFlowEntries[i];
      final valueString = entry.title.replaceAll("Peak Flow: ", "");
      final value = double.tryParse(valueString) ?? 0;

      if (value > 0) {
        spots.add(FlSpot(i.toDouble(), value));
        // Formatieren: "12. Nov" oder "12.11."
        dates.add(DateFormat('d.MM.', 'de_DE').format(entry.date));
      }
    }

    // --- 2. SYMPTOM ANALYSE ---
    final symptomEntries = entries.where((e) => e.type == EntryType.symptom).toList();
    Map<String, int> stats = {};

    for (var entry in symptomEntries) {
      // Titel ist z.B. "Husten (5), Atemnot (3)"
      // Wir entfernen die Stärke "(x)" und splitten am Komma
      final rawParts = entry.title.split(", ");
      for (var part in rawParts) {
        // "Husten (5)" -> "Husten"
        final cleanName = part.replaceAll(RegExp(r'\s\(\d+\)'), '');
        if (stats.containsKey(cleanName)) {
          stats[cleanName] = stats[cleanName]! + 1;
        } else {
          stats[cleanName] = 1;
        }
      }
    }

    // Sortieren nach Häufigkeit (Top zuerst)
    final sortedSymptoms = stats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    setState(() {
      _peakFlowSpots = spots;
      _peakFlowDates = dates;
      if (spots.isNotEmpty) {
        _maxX = (spots.length - 1).toDouble();
      }
      _symptomStats = stats;
      _topSymptoms = sortedSymptoms;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeService().colors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text("Verlauf & Analyse", style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TEIL 1: PEAK FLOW KURVE
            Text("Peak Flow Verlauf", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colors.textSecondary)),
            const SizedBox(height: 20),
            _buildPeakFlowChart(colors),
            const SizedBox(height: 30),

            // TEIL 2: SYMPTOM BALKEN
            Text("Häufigste Beschwerden", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colors.textSecondary)),
            const SizedBox(height: 20),
            _buildSymptomChart(colors),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPeakFlowChart(AppPalette colors) {
    if (_peakFlowSpots.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(24)),
        child: Center(child: Text("Noch keine Messungen", style: TextStyle(color: colors.textSecondary))),
      );
    }

    return Container(
      height: 350, // Etwas höher für die Datums-Labels
      padding: const EdgeInsets.fromLTRB(0, 24, 24, 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: LineChart(
        LineChartData(
            gridData: const FlGridData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 100,
                      getTitlesWidget: (val, meta) => Text(val.toInt().toString(), style: TextStyle(fontSize: 10, color: colors.textSecondary))
                  )
              ),
              // HIER IST DAS DATUM:
              bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1, // Jeden Punkt beschriften (kann bei vielen Daten zu eng werden)
                      getTitlesWidget: (val, meta) {
                        int index = val.toInt();
                        if (index >= 0 && index < _peakFlowDates.length) {
                          // Wir zeigen nur jedes x-te Datum an, wenn es viele sind
                          if (_peakFlowDates.length > 7 && index % 2 != 0) return const SizedBox.shrink();

                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                                _peakFlowDates[index],
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: colors.textSecondary)
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }
                  )
              ),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            minX: _minX,
            maxX: _maxX,
            minY: 0,
            maxY: 800,
            lineBarsData: [
              LineChartBarData(
                spots: _peakFlowSpots,
                isCurved: true,
                color: colors.primary,
                barWidth: 4,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: true),
                belowBarData: BarAreaData(show: true, color: colors.primary.withOpacity(0.1)),
              ),
            ],
            extraLinesData: ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(y: 400, color: colors.statusGood.withOpacity(0.5), strokeWidth: 2, dashArray: [5, 5]),
                  HorizontalLine(y: 250, color: colors.statusDanger.withOpacity(0.5), strokeWidth: 2, dashArray: [5, 5]),
                ]
            )
        ),
      ),
    );
  }

  Widget _buildSymptomChart(AppPalette colors) {
    if (_topSymptoms.isEmpty) {
      return Container(
        height: 100,
        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(24)),
        child: Center(child: Text("Keine Symptome erfasst", style: TextStyle(color: colors.textSecondary))),
      );
    }

    // Wir nehmen maximal die Top 5, damit es ins Bild passt
    final displayList = _topSymptoms.take(5).toList();
    // Höchster Wert für Skalierung (damit der Balken voll wird)
    int maxCount = displayList.first.value;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: displayList.map((entry) {
          double percentage = entry.value / maxCount;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              children: [
                // Name
                SizedBox(
                  width: 100,
                  child: Text(entry.key, style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary, fontSize: 13)),
                ),
                const SizedBox(width: 12),
                // Balken
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        height: 12,
                        decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(6)),
                      ),
                      FractionallySizedBox(
                        widthFactor: percentage,
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: _getSymptomColor(entry.key, colors),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Anzahl
                Text("${entry.value}x", style: TextStyle(fontWeight: FontWeight.bold, color: colors.textSecondary, fontSize: 12)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getSymptomColor(String symptom, AppPalette colors) {
    if (symptom.contains("Atemnot")) return colors.statusDanger;
    if (symptom.contains("Husten")) return colors.statusWarning;
    return colors.primary;
  }
}