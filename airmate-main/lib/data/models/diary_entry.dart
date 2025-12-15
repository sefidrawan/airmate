import 'package:isar/isar.dart';
import 'package:flutter/material.dart';

// Diese Zeile ist entscheidend, damit der Code-Generator weiß, wohin er schreiben soll.
// Der Name muss exakt wie deine Datei heißen, nur mit .g.dart am Ende.
part 'diary_entry.g.dart';

// Wir registrieren das Enum, damit Isar weiß, wie es gespeichert werden soll.
enum EntryType { peakFlow, medication, symptom, test }

@collection
class DiaryEntry {
  // Isar nutzt standardmäßig einen Integer als ID.
  // autoIncrement bedeutet: Die Datenbank zählt automatisch hoch (1, 2, 3...).
  Id id = Isar.autoIncrement;

  late DateTime date;

  @Enumerated(EnumType.name) // Speichert z.B. "peakFlow" als String in der DB (lesbarer)
  late EntryType type;

  late String title;
  late String value;

  // Isar kann keine Flutter-UI-Objekte wie 'Color' oder 'IconData' direkt speichern.
  // Wir speichern stattdessen deren Zahlenwerte (int).
  late int iconCodePoint;
  late int colorValue;

  // --- Helfer für die UI ---
  // @ignore bedeutet: Isar soll diese Getter ignorieren, sie sind nur für uns zur Anzeige.

  @ignore
  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  @ignore
  Color get color => Color(colorValue);

  // --- Konstruktor ---
  DiaryEntry({
    this.id = Isar.autoIncrement,
    required this.date,
    required this.type,
    required this.title,
    required this.value,
    IconData? icon,
    Color? color,
  }) {
    // Hier wandeln wir die UI-Daten in Datenbank-Zahlen um
    iconCodePoint = icon?.codePoint ?? Icons.note.codePoint;
    colorValue = color?.value ?? Colors.blue.value;
  }
}