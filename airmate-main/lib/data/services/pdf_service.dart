import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// Services
import 'diary_service.dart';
import 'user_service.dart';
import '../models/diary_entry.dart';

class PdfService {
  /// Generiert das PDF und öffnet den "Drucken/Teilen" Dialog
  Future<void> generateAndShowReport() async {
    final pdf = pw.Document();

    // 1. Daten laden
    final user = await UserService().getUserData();
    final entries = DiaryService().entriesNotifier.value; // Holt aktuelle Daten aus dem Service

    // Nur relevante Einträge der letzten 30 Tage (optional)
    // final recentEntries = entries.where((e) => e.date.isAfter(DateTime.now().subtract(const Duration(days: 30)))).toList();
    // Wir nehmen erstmal alle für den kompletten Verlauf:
    final sortedEntries = List<DiaryEntry>.from(entries)..sort((a, b) => b.date.compareTo(a.date));

    // 2. Schriften laden (Google Fonts für PDF)
    final fontRegular = await PdfGoogleFonts.openSansRegular();
    final fontBold = await PdfGoogleFonts.openSansBold();

    // 3. Peak Flow Daten für das Diagramm vorbereiten
    final peakFlowData = _getPeakFlowPoints(sortedEntries);

    // 4. Statistiken berechnen
    final stats = _calculateStats(sortedEntries);

    // 5. PDF Seite bauen
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        build: (pw.Context context) {
          return [
            _buildHeader(user),
            pw.SizedBox(height: 20),
            _buildStatistics(stats),
            pw.SizedBox(height: 20),
            if (peakFlowData.isNotEmpty) _buildChart(peakFlowData),
            pw.SizedBox(height: 20),
            pw.Text("Detailliertes Tagebuch", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildTable(sortedEntries),
            pw.SizedBox(height: 20),
            _buildFooter(),
          ];
        },
      ),
    );

    // 6. Vorschau anzeigen
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Airmate_Report_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.pdf',
    );
  }

  // --- HELPER METHODEN ---

  pw.Widget _buildHeader(Map<String, dynamic> user) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Asthma Gesundheitsbericht", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blueAccent)),
            pw.Text("Erstellt mit Airmate am ${DateFormat('dd.MM.yyyy').format(DateTime.now())}"),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(user['name'] ?? 'Patient', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.Text("${user['age'] ?? '-'} Jahre, ${user['height'] ?? '-'} cm"),
            pw.Text("Asthma Typ: ${user['asthmaType'] ?? '-'}"),
          ],
        )
      ],
    );
  }

  pw.Widget _buildStatistics(Map<String, String> stats) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        color: PdfColors.grey100,
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: stats.entries.map((e) => pw.Column(
          children: [
            pw.Text(e.value, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
            pw.Text(e.key, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
          ],
        )).toList(),
      ),
    );
  }

  pw.Widget _buildChart(List<pw.PointChartValue> data) {
    return pw.Container(
      height: 200,
      child: pw.Chart(
        title: pw.Text("Peak Flow Verlauf (L/min)"),
        grid: pw.CartesianGrid(
          xAxis: pw.FixedAxis.fromStrings(
            List.generate(data.length, (index) => (index + 1).toString()),
            marginStart: 10,
            marginEnd: 10,
          ),
          yAxis: pw.FixedAxis(
            [0, 200, 400, 600, 800],
            divisions: true,
          ),
        ),
        datasets: [
          pw.LineDataSet(
            drawSurface: true,
            isCurved: true,
            drawPoints: true,
            color: PdfColors.blue,
            data: data,
          ),
        ],
      ),
    );
  }

  pw.Widget _buildTable(List<DiaryEntry> entries) {
    return pw.TableHelper.fromTextArray(
      headers: ['Datum', 'Zeit', 'Typ', 'Beschreibung', 'Wert'],
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueAccent),
      rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
      cellAlignment: pw.Alignment.centerLeft,
      data: entries.map((e) {
        return [
          DateFormat('dd.MM.yyyy').format(e.date),
          DateFormat('HH:mm').format(e.date),
          e.type.name.toUpperCase(),
          e.title,
          e.value, // Hier steht z.B. "450 L/min" oder "Symptomfrei"
        ];
      }).toList(),
    );
  }

  pw.Widget _buildFooter() {
    return pw.Align(
      alignment: pw.Alignment.center,
      child: pw.Text(
        "Dieses Dokument dient zur Unterstützung der ärztlichen Diagnose und ersetzt keinen Arztbesuch.",
        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  // --- LOGIK HELPER ---

  List<pw.PointChartValue> _getPeakFlowPoints(List<DiaryEntry> entries) {
    // Filtern nach Peak Flow
    final peaks = entries.where((e) => e.type == EntryType.peakFlow).toList();
    // Sortieren (älteste zuerst für Chart von links nach rechts)
    peaks.sort((a, b) => a.date.compareTo(b.date));

    List<pw.PointChartValue> points = [];
    for (int i = 0; i < peaks.length; i++) {
      // Wir holen die Zahl aus dem String "Peak Flow: 450"
      final val = int.tryParse(peaks[i].title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      if (val > 0) {
        points.add(pw.PointChartValue(i.toDouble(), val.toDouble()));
      }
    }
    // Wir nehmen nur die letzten 20 Werte, damit das Chart nicht explodiert
    if (points.length > 20) {
      points = points.sublist(points.length - 20);
    }
    return points;
  }

  Map<String, String> _calculateStats(List<DiaryEntry> entries) {
    int totalSymptoms = entries.where((e) => e.type == EntryType.symptom).length;
    int totalMeds = entries.where((e) => e.type == EntryType.medication).length;

    // Durchschnitt Peak Flow
    final peaks = entries.where((e) => e.type == EntryType.peakFlow).toList();
    int avgPeak = 0;
    if (peaks.isNotEmpty) {
      int sum = 0;
      int count = 0;
      for (var p in peaks) {
        final val = int.tryParse(p.title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        if (val > 0) {
          sum += val;
          count++;
        }
      }
      if (count > 0) avgPeak = (sum / count).toInt();
    }

    return {
      "Ø Peak Flow": "$avgPeak L/min",
      "Symptome": "$totalSymptoms x",
      "Medikation": "$totalMeds x",
    };
  }
}