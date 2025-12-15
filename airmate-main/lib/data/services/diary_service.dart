import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

// Models & Services
import '../models/diary_entry.dart';
import 'user_service.dart';
import 'theme_service.dart';
import 'peak_flow_calculator.dart';

class DiaryService {
  static final DiaryService _instance = DiaryService._internal();
  factory DiaryService() => _instance;
  DiaryService._internal();

  late Isar _isar;
  bool _isInitialized = false;

  // Der Notifier für die UI (Dashboard & Verlauf hören hier zu)
  final ValueNotifier<List<DiaryEntry>> entriesNotifier = ValueNotifier([]);

  // --- 1. INITIALISIERUNG ---
  Future<void> init() async {
    if (_isInitialized) return;

    final dir = await getApplicationDocumentsDirectory();

    _isar = await Isar.open(
      [DiaryEntrySchema],
      directory: dir.path,
    );

    _isInitialized = true;
    _loadEntries();

    // Watcher: Automatisch neu laden, wenn sich die DB ändert
    _isar.diaryEntrys.watchLazy().listen((_) {
      _loadEntries();
    });
  }

  // --- 2. DATEN LADEN ---
  Future<void> _loadEntries() async {
    if (!_isInitialized) await init();

    final entries = await _isar.diaryEntrys
        .where()
        .sortByDateDesc()
        .findAll();

    entriesNotifier.value = entries;
  }

  // --- 3. STANDARD HINZUFÜGEN ---
  Future<void> addEntry(DiaryEntry entry) async {
    if (!_isInitialized) await init();

    await _isar.writeTxn(() async {
      await _isar.diaryEntrys.put(entry);
    });
  }

  // --- 4. SMART HINZUFÜGEN (Mit Berechnung) ---
  Future<void> addEntryWithCalculation(DiaryEntry entry) async {
    if (!_isInitialized) await init();

    DiaryEntry finalEntry = entry;

    if (entry.type == EntryType.peakFlow) {
      final user = await UserService().getUserData();

      final height = (user['height'] as num?)?.toInt() ?? 175;
      final gender = (user['gender'] as String?) ?? 'male';
      final age = (user['age'] as int?) ?? 30;

      final measuredValue = int.tryParse(entry.title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

      if (measuredValue > 0) {
        final predicted = PeakFlowCalculator.calculatePredictedValue(
            age: age,
            heightCm: height,
            gender: gender
        );

        final zone = PeakFlowCalculator.evaluate(measuredValue, predicted);
        final zoneText = PeakFlowCalculator.getZoneText(zone);
        final int percent = (measuredValue / predicted * 100).toInt();

        final colors = ThemeService().colors;
        Color determinedColor;
        switch (zone) {
          case PeakFlowZone.green:
            determinedColor = colors.statusGood;
            break;
          case PeakFlowZone.yellow:
            determinedColor = colors.statusWarning;
            break;
          case PeakFlowZone.red:
            determinedColor = colors.statusDanger;
            break;
        }

        finalEntry = DiaryEntry(
          date: entry.date,
          type: entry.type,
          title: entry.title,
          value: "$zoneText ($percent%) | Soll: $predicted L/min",
          icon: entry.icon,
          color: determinedColor,
        );
      }
    }

    await addEntry(finalEntry);
  }

  // --- 5. UPDATE (DIESE METHODE FEHLTE) ---
  Future<void> updateEntry(DiaryEntry entry) async {
    if (!_isInitialized) await init();

    await _isar.writeTxn(() async {
      // In Isar ist put() sowohl für Insert als auch Update zuständig (basierend auf der ID)
      await _isar.diaryEntrys.put(entry);
    });
  }

  // --- 6. LÖSCHEN ---
  Future<void> deleteEntry(int id) async {
    if (!_isInitialized) await init();

    await _isar.writeTxn(() async {
      await _isar.diaryEntrys.delete(id);
    });
  }

  // --- 7. LETZTEN PEAK FLOW HOLEN ---
  int getLastPeakFlow() {
    final entries = entriesNotifier.value;
    try {
      final lastEntry = entries.firstWhere((e) => e.type == EntryType.peakFlow);
      return int.tryParse(lastEntry.title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    } catch (e) {
      return 0;
    }
  }
}