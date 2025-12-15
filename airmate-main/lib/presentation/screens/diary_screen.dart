import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// Services & Models
import '../../data/models/diary_entry.dart';
import '../../data/services/diary_service.dart';
import '../../data/services/user_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/models/medication_data.dart';
import '../../data/services/pdf_service.dart';

// Widgets & Theme
import '../widgets/dialog_helpers.dart';
import '../widgets/act_test_modal.dart';
import '../theme/app_palette.dart';
import '../theme/app_dimens.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  DateTime _selectedDate = DateTime.now();
  final DiaryService _diaryService = DiaryService();

  // Controller für den Zeitstrahl
  late ScrollController _dateScrollController;

  @override
  void initState() {
    super.initState();
    _dateScrollController = ScrollController();

    // Start-Position berechnen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_dateScrollController.hasClients) {
        double screenWidth = MediaQuery.of(context).size.width;
        // (30 items * 72px) - (Halber Bildschirm) + (Halbes Item)
        // 72 = 60 width + 12 margin
        double offset = (30 * 72.0) - (screenWidth / 2) + 30;
        _dateScrollController.jumpTo(offset);
      }
    });
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // DATUM AUSWÄHLEN (Kalender)
  // ---------------------------------------------------------------------------
  Future<void> _pickDate() async {
    final colors = ThemeService().colors;
    final bool isDark = colors.background.computeLuminance() < 0.5;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            useMaterial3: true,
            brightness: isDark ? Brightness.dark : Brightness.light,
            colorScheme: ColorScheme(
              brightness: isDark ? Brightness.dark : Brightness.light,
              primary: colors.primary,
              onPrimary: colors.textInverse,
              surface: colors.surface,
              onSurface: colors.textPrimary,
              error: colors.statusDanger,
              onError: Colors.white,
              secondary: colors.secondary,
              onSecondary: Colors.white,
            ),
            dialogBackgroundColor: colors.surface,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && !isSameDay(picked, _selectedDate)) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // ---------------------------------------------------------------------------
  // PDF REPORT
  // ---------------------------------------------------------------------------
  Future<void> _generatePdf() async {
    final pdf = pw.Document();

    // Fonts laden
    final font = await PdfGoogleFonts.nunitoExtraLight();
    final boldFont = await PdfGoogleFonts.nunitoBold();

    final themeColors = ThemeService().colors;
    final pdfPrimaryColor = PdfColor.fromInt(themeColors.primary.value);
    final pdfSecondaryColor = PdfColor.fromInt(themeColors.secondary.value);
    final pdfTextColor = PdfColor.fromInt(themeColors.textPrimary.value);

    // Daten laden
    final userData = await UserService().getUserData();
    final entries = _diaryService.entriesNotifier.value;

    // Daten filtern und sortieren
    final peakFlowEntries = entries.where((e) => e.type == EntryType.peakFlow).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final actEntries = entries.where((e) => e.type == EntryType.test).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    // Chart Daten vorbereiten
    final peakFlowData = <pw.PointChartValue>[];
    for (int i = 0; i < peakFlowEntries.length; i++) {
      final val = int.tryParse(peakFlowEntries[i].title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      if (val > 0) {
        peakFlowData.add(pw.PointChartValue(i.toDouble(), val.toDouble()));
      }
    }

    final actData = <pw.PointChartValue>[];
    for (int i = 0; i < actEntries.length; i++) {
      final val = int.tryParse(actEntries[i].title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      if (val > 0) {
        actData.add(pw.PointChartValue(i.toDouble(), val.toDouble()));
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font, bold: boldFont), // Theme setzen
        build: (pw.Context context) {
          return [
            // HEADER
            pw.Header(
                level: 0,
                child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Airmate Report", style: pw.TextStyle(font: boldFont, fontSize: 24, color: pdfTextColor)),
                      pw.Text(DateFormat('dd.MM.yyyy').format(DateTime.now()), style: pw.TextStyle(font: font, fontSize: 14, color: PdfColors.grey)),
                    ]
                )
            ),
            pw.SizedBox(height: 10),

            // USER INFO
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  color: PdfColor.fromInt(0xFFF5F5F5)
              ),
              child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _buildPdfProfileItem("Name", userData['name'], boldFont, font),
                    _buildPdfProfileItem("Geschlecht", userData['gender'] == 'male' ? 'Mann' : 'Frau', boldFont, font),
                    _buildPdfProfileItem("Größe", "${userData['height'].toStringAsFixed(0)} cm", boldFont, font),
                    _buildPdfProfileItem("Gewicht", "${userData['weight'].toStringAsFixed(1)} kg", boldFont, font),
                  ]
              ),
            ),
            pw.SizedBox(height: 20),

            // PEAK FLOW CHART
            if (peakFlowData.isNotEmpty) ...[
              pw.Text("Peak-Flow Verlauf (L/min)", style: pw.TextStyle(font: boldFont, fontSize: 14, color: pdfTextColor)),
              pw.SizedBox(height: 10),
              pw.Container(
                  height: 150,
                  child: pw.Chart(
                      grid: pw.CartesianGrid(
                        xAxis: pw.FixedAxis(
                            List.generate(peakFlowData.length, (i) => i.toDouble()),
                            ticks: true
                        ),
                        yAxis: pw.FixedAxis(
                            [0, 200, 400, 600, 800],
                            divisions: true
                        ),
                      ),
                      datasets: [
                        pw.LineDataSet(
                          drawSurface: true,
                          isCurved: true,
                          drawPoints: true,
                          pointSize: 4,
                          color: pdfPrimaryColor,
                          surfaceColor: PdfColor(pdfPrimaryColor.red, pdfPrimaryColor.green, pdfPrimaryColor.blue, 0.2),
                          data: peakFlowData,
                        )
                      ]
                  )
              ),
              pw.SizedBox(height: 20),
            ],

            // ACT TEST CHART
            if (actData.isNotEmpty) ...[
              pw.Text("ACT Asthma-Test (Punkte)", style: pw.TextStyle(font: boldFont, fontSize: 14, color: pdfTextColor)),
              pw.SizedBox(height: 10),
              pw.Container(
                  height: 150,
                  child: pw.Chart(
                      grid: pw.CartesianGrid(
                          xAxis: pw.FixedAxis(
                              List.generate(actData.length, (i) => i.toDouble()),
                              ticks: true
                          ),
                          yAxis: pw.FixedAxis(
                              [0, 5, 10, 15, 20, 25],
                              divisions: true
                          )
                      ),
                      datasets: [
                        pw.LineDataSet(
                            drawSurface: false,
                            isCurved: false,
                            drawPoints: true,
                            pointSize: 5,
                            color: PdfColors.green,
                            data: actData
                        )
                      ]
                  )
              ),
              pw.SizedBox(height: 20),
            ],

            // TABELLE
            pw.Text("Historie (Symptome & Werte)", style: pw.TextStyle(font: boldFont, fontSize: 16, color: pdfTextColor)),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              context: context,
              border: pw.TableBorder.all(color: PdfColors.grey300),
              headerStyle: pw.TextStyle(font: boldFont, color: PdfColors.white),
              headerDecoration: pw.BoxDecoration(color: pdfSecondaryColor),
              cellStyle: pw.TextStyle(font: font, fontSize: 10),
              headers: ['Datum', 'Zeit', 'Typ', 'Beschreibung', 'Wert'],
              data: entries.map((e) => [
                DateFormat('dd.MM.').format(e.date),
                DateFormat('HH:mm').format(e.date),
                _getEntryTypeName(e.type),
                e.title,
                e.value
              ]).toList(),
            ),
          ];
        },
      ),
    );

    // PDF TEILEN / DRUCKEN
    // Das öffnet den nativen Share-Dialog, wo man "In Dateien sichern" wählen kann.
    await Printing.sharePdf(bytes: await pdf.save(), filename: 'airmate_report.pdf');
  }

  pw.Widget _buildPdfProfileItem(String label, String value, pw.Font lFont, pw.Font vFont) {
    return pw.Column(
        children: [
          pw.Text(label, style: pw.TextStyle(font: lFont, fontSize: 10, color: PdfColors.grey700)),
          pw.Text(value, style: pw.TextStyle(font: vFont, fontSize: 12, fontWeight: pw.FontWeight.bold))
        ]
    );
  }

  String _getEntryTypeName(EntryType type) {
    switch (type) {
      case EntryType.peakFlow: return "Messung";
      case EntryType.medication: return "Medis";
      case EntryType.symptom: return "Symptom";
      case EntryType.test: return "Test";
      default: return "";
    }
  }

  // ---------------------------------------------------------------------------
  // EDIT ENTRY DIALOG
  // ---------------------------------------------------------------------------
  void _showEditDialog(DiaryEntry entry) {
    final colors = ThemeService().colors;
    final titleController = TextEditingController(text: entry.title);
    final valueController = TextEditingController(text: entry.value);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius)),
        title: Text("Eintrag bearbeiten", style: TextStyle(color: colors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: "Titel", labelStyle: TextStyle(color: colors.textSecondary)),
              style: TextStyle(color: colors.textPrimary),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: valueController,
              decoration: InputDecoration(labelText: "Wert / Notiz", labelStyle: TextStyle(color: colors.textSecondary)),
              style: TextStyle(color: colors.textPrimary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Abbrechen", style: TextStyle(color: colors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: colors.primary, foregroundColor: Colors.white),
            onPressed: () {
              final updated = DiaryEntry(
                id: entry.id, // ID beibehalten!
                date: entry.date,
                type: entry.type,
                icon: entry.icon,
                color: entry.color,
                title: titleController.text,
                value: valueController.text,
              );
              _diaryService.updateEntry(updated);
              Navigator.pop(context);
            },
            child: const Text("Speichern"),
          )
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // UI BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppPalette>(
        valueListenable: ThemeService().paletteNotifier,
        builder: (context, colors, child) {

          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(
              title: const Text('Tagebuch'),
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(color: colors.textPrimary, fontSize: AppDimens.fontBig, fontWeight: FontWeight.bold),
              iconTheme: IconThemeData(color: colors.textPrimary),
              actions: [
                _buildAppBarAction(
                    icon: Icons.calendar_today_rounded,
                    tooltip: "Datum",
                    colors: colors,
                    onTap: _pickDate
                ),
                _buildAppBarAction(
                    icon: Icons.picture_as_pdf_rounded,
                    tooltip: "PDF Report",
                    colors: colors,
                    onTap: _generatePdf
                ),
                const SizedBox(width: AppDimens.p12),
              ],
            ),
            body: Column(
              children: [
                // ZEITSTRAHL (-30 bis +30 Tage)
                _buildDateStrip(colors),

                const SizedBox(height: AppDimens.p20),

                // AKTIONEN
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimens.p20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSameDay(_selectedDate, DateTime.now())
                            ? "Eintrag für HEUTE hinzufügen"
                            : "Eintrag für ${DateFormat('dd.MM.').format(_selectedDate)}",
                        style: TextStyle(fontSize: AppDimens.fontSubTitle, fontWeight: FontWeight.bold, color: colors.textSecondary),
                      ),
                      const SizedBox(height: AppDimens.p16),
                      Row(
                        children: [
                          _buildActionButton("Symptome", Icons.sick_outlined, colors.statusWarning, colors, () {
                            DialogHelpers.showSymptomDialog(context, (title, value, severity) {
                              _diaryService.addEntry(DiaryEntry(
                                  date: _selectedDate, type: EntryType.symptom, title: title, value: value, icon: Icons.sick_outlined, color: colors.statusWarning));
                            });
                          }),
                          const SizedBox(width: AppDimens.p12),
                          _buildActionButton("Medis", Icons.medication_outlined, colors.primary, colors, _showQuickMedDialog),
                        ],
                      ),
                      const SizedBox(height: AppDimens.p12),
                      Row(
                        children: [
                          _buildActionButton("Peak Flow", Icons.speed, colors.secondary, colors, () {
                            DialogHelpers.showPeakFlowDialog(context, (value, zone, color) {
                              // HIER: Smart Calculation nutzen!
                              _diaryService.addEntryWithCalculation(DiaryEntry(
                                  date: _selectedDate,
                                  type: EntryType.peakFlow,
                                  title: "Peak Flow: $value",
                                  value: zone,
                                  icon: Icons.speed,
                                  color: color
                              ));
                            });
                          }),
                          const SizedBox(width: AppDimens.p12),
                          _buildActionButton("Selbsttest", Icons.assignment_turned_in_outlined, colors.statusGood, colors, () {
                            showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
                                builder: (c) => ActTestModal(onSave: (s, t, col) {
                                  _diaryService.addEntry(DiaryEntry(date: _selectedDate, type: EntryType.test, title: "ACT: $s", value: t, icon: Icons.assignment_turned_in, color: col));
                                }));
                          }),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppDimens.p24),

                // LISTE
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
                    ),
                    child: ValueListenableBuilder<List<DiaryEntry>>(
                      valueListenable: _diaryService.entriesNotifier,
                      builder: (context, allEntries, child) {
                        final selectedEntries = allEntries.where((e) => isSameDay(e.date, _selectedDate)).toList();

                        if (selectedEntries.isEmpty) return _buildEmptyState(colors);

                        return ListView.builder(
                          padding: const EdgeInsets.all(AppDimens.p24),
                          itemCount: selectedEntries.length,
                          itemBuilder: (context, index) {
                            final entry = selectedEntries[index];

                            // DISMISSIBLE = Wischen zum Löschen
                            return Dismissible(
                              key: Key(entry.id.toString()), // Isar ID ist int, muss String sein für Key
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                margin: const EdgeInsets.only(bottom: AppDimens.p12),
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: colors.statusDanger,
                                  borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
                                ),
                                child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                              ),
                              confirmDismiss: (dir) async {
                                return await showDialog(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      backgroundColor: colors.surface,
                                      title: Text("Löschen?", style: TextStyle(color: colors.textPrimary)),
                                      content: Text("Eintrag unwiderruflich entfernen?", style: TextStyle(color: colors.textSecondary)),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text("Abbrechen", style: TextStyle(color: colors.textSecondary))),
                                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text("Löschen", style: TextStyle(color: colors.statusDanger, fontWeight: FontWeight.bold))),
                                      ],
                                    )
                                );
                              },
                              onDismissed: (dir) {
                                // WICHTIG: Isar erwartet int, aber entry.id ist ja schon int
                                _diaryService.deleteEntry(entry.id);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text("Eintrag entfernt"), backgroundColor: colors.statusDanger));
                              },
                              child: _buildEntryCard(entry, colors),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        }
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildAppBarAction({
    required IconData icon,
    required String tooltip,
    required AppPalette colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: AppDimens.p8),
        padding: const EdgeInsets.all(AppDimens.p8),
        decoration: BoxDecoration(
            color: colors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: colors.textSecondary.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              )
            ]
        ),
        child: Icon(icon, color: colors.textPrimary, size: AppDimens.iconMedium),
      ),
    );
  }

  Widget _buildDateStrip(AppPalette colors) {
    return SizedBox(
      height: 85,
      child: ListView.builder(
        controller: _dateScrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.p16),
        itemCount: 61, // -30 bis +30
        itemBuilder: (context, index) {
          // Index 30 = Heute
          final int offset = index - 30;
          final date = DateTime.now().add(Duration(days: offset));

          final isSelected = isSameDay(date, _selectedDate);
          final isToday = isSameDay(date, DateTime.now());

          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              width: 60, margin: const EdgeInsets.only(right: AppDimens.p12),
              decoration: BoxDecoration(
                // Heute: Primärfarbe, sonst Surface
                color: isSelected
                    ? colors.primary
                    : (isToday ? colors.primary.withOpacity(0.1) : colors.surface),
                borderRadius: BorderRadius.circular(AppDimens.buttonBorderRadius),
                border: isSelected ? null : Border.all(color: isToday ? colors.primary : Colors.grey.withOpacity(0.2), width: isToday ? 2 : 1),
                boxShadow: isSelected ? [BoxShadow(color: colors.primary.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))] : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                      isToday ? "HEUTE" : DateFormat('E', 'de_DE').format(date).substring(0, 2).toUpperCase(),
                      style: TextStyle(
                          fontSize: isToday ? 10 : 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white70 : (isToday ? colors.primary : colors.textSecondary)
                      )
                  ),
                  const SizedBox(height: 4),
                  Text(
                      DateFormat('d').format(date),
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : (isToday ? colors.primary : colors.textPrimary)
                      )
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color iconColor, AppPalette colors, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.p16),
          decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppDimens.buttonBorderRadius),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]
          ),
          child: Column(children: [
            Container(
                padding: const EdgeInsets.all(AppDimens.p8),
                decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: AppDimens.iconLarge)
            ),
            const SizedBox(height: AppDimens.p8),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppDimens.fontBody, color: colors.textPrimary)),
          ],
          ),
        ),
      ),
    );
  }

  void _showQuickMedDialog() {
    final colors = ThemeService().colors;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20))
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text("Medikament wählen", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colors.textPrimary)),
              const SizedBox(height: 10),

              Expanded(
                child: ListView.separated(
                  itemCount: commonMedsDE.length,
                  separatorBuilder: (c, i) => Divider(color: Colors.grey.withOpacity(0.1)),
                  itemBuilder: (context, index) {
                    final med = commonMedsDE[index];

                    Color iconColor;
                    IconData iconData;

                    if (med.type == 'Reliever') {
                      iconColor = colors.statusDanger;
                      iconData = Icons.emergency;
                    } else if (med.type == 'Dual') {
                      iconColor = colors.statusWarning;
                      iconData = Icons.healing;
                    } else {
                      iconColor = colors.primary;
                      iconData = Icons.medication;
                    }

                    return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle),
                            child: Icon(iconData, color: iconColor)
                        ),
                        title: Text(med.name, style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary)),
                        subtitle: Text(med.activeIngredient, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                        trailing: Icon(Icons.add_circle_outline, color: colors.textSecondary),
                        onTap: () {
                          _diaryService.addEntry(DiaryEntry(
                              date: _selectedDate,
                              type: EntryType.medication,
                              title: med.name,
                              value: "Eingenommen (${med.type})",
                              icon: Icons.check_circle_outline,
                              color: iconColor
                          ));
                          Navigator.pop(context);
                        }
                    );
                  },
                ),
              )
            ]
        ),
      ),
    );
  }

  bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _buildEmptyState(AppPalette colors) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.event_note, size: 60, color: colors.textSecondary.withOpacity(0.3)), const SizedBox(height: 16), Text("Keine Einträge für dieses Datum", style: TextStyle(color: colors.textSecondary))]));
  }

  Widget _buildEntryCard(DiaryEntry entry, AppPalette colors) {
    return GestureDetector(
      onLongPress: () => _showEditDialog(entry),
      child: Container(
          margin: const EdgeInsets.only(bottom: AppDimens.p12),
          padding: const EdgeInsets.all(AppDimens.p16),
          decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius), border: Border.all(color: Colors.grey.withOpacity(0.2))),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(AppDimens.p8), decoration: BoxDecoration(color: entry.color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(entry.icon, color: entry.color, size: AppDimens.iconMedium)),
            const SizedBox(width: AppDimens.p16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppDimens.fontSubTitle, color: colors.textPrimary)), if (entry.value.isNotEmpty) Text(entry.value, style: TextStyle(color: colors.textSecondary, fontSize: AppDimens.fontBody))])),
            Text(DateFormat('HH:mm').format(entry.date), style: TextStyle(color: colors.textSecondary, fontSize: AppDimens.fontSmall))
          ])
      ),
    );
  }
}