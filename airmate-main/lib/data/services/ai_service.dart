import 'dart:convert';
import 'package:flutter/foundation.dart'; // Für debugPrint
import 'package:http/http.dart' as http;

// Deine Services & Models
import 'diary_service.dart';
import 'user_service.dart';
import '../models/diary_entry.dart';

class AiService {
  // Dein Groq API Key
  static const String _apiKey = '';
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  final DiaryService _diaryService = DiaryService();

  // Gedächtnis der AI (Chat-Historie)
  final List<Map<String, String>> _conversationHistory = [];

  // Löscht das Gedächtnis (z.B. beim Ausloggen oder Chat-Neustart)
  void clearHistory() {
    _conversationHistory.clear();
  }

  Future<String> sendMessage(String userMessage) async {
    try {
      // 1. System-Kontext bauen (Das "Gehirn" mit aktuellen Daten füttern)
      final systemPrompt = await _buildSmartSystemContext();

      // 2. Nachrichtenliste aufbauen: System -> Historie -> Neue Frage
      final List<Map<String, String>> messages = [
        {"role": "system", "content": systemPrompt},
        ..._conversationHistory, // Das bisherige Gespräch einfügen
        {"role": "user", "content": userMessage}
      ];

      // 3. Anfrage an Groq senden
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile", // Dein gewähltes Modell
          "messages": messages,
          "temperature": 0.6, // Kreativität (0.0 = Roboter, 1.0 = Dichter)
          "max_tokens": 500,  // Länge der Antwort
        }),
      );

      if (response.statusCode == 200) {
        // Daten entpacken (utf8.decode ist wichtig für Umlaute!)
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final aiReply = data['choices'][0]['message']['content'].toString().trim();

        // 4. Gespräch in der Historie speichern
        _conversationHistory.add({"role": "user", "content": userMessage});
        _conversationHistory.add({"role": "assistant", "content": aiReply});

        // Historie begrenzen (letzte 6 Nachrichtenpaare), um Token zu sparen
        if (_conversationHistory.length > 12) {
          _conversationHistory.removeRange(0, 2);
        }

        return aiReply;
      } else {
        debugPrint("Groq Fehler: ${response.body}");
        return "Entschuldigung, mein Gehirn ist gerade kurz offline (Fehler ${response.statusCode}). Versuch es gleich nochmal.";
      }

    } catch (e) {
      debugPrint("Netzwerkfehler: $e");
      return "Ich kann den Server nicht erreichen. Bitte überprüfe deine Internetverbindung.";
    }
  }

  // --- DER KONTEXT-BUILDER ---
  Future<String> _buildSmartSystemContext() async {
    // 1. Nutzerdaten holen (Mit Fallback, falls Name leer ist)
    final userData = await UserService().getUserData();
    final userName = userData['name'] ?? "Nutzer";
    final asthmaType = userData['asthmaType'] ?? "Unbekannt";

    // 2. Peak Flow Analyse
    final peakFlow = _diaryService.getLastPeakFlow();
    String peakFlowStatus = "unbekannt";
    if (peakFlow > 450) peakFlowStatus = "Gut (Grüner Bereich)";
    else if (peakFlow > 300) peakFlowStatus = "Warnung (Gelber Bereich)";
    else if (peakFlow > 0) peakFlowStatus = "Gefahr (Roter Bereich)";

    // 3. Tagebuch sortieren und lesbar machen
    final entries = _diaryService.entriesNotifier.value;

    // Wir nehmen die letzten 10 Einträge
    final recentEntries = entries.take(10).map((e) {
      final dateStr = "${e.date.day}.${e.date.month}. ${e.date.hour}:${e.date.minute}";

      String typeStr = "";
      switch (e.type) {
        case EntryType.peakFlow: typeStr = "Messung"; break;
        case EntryType.medication: typeStr = "Medikament"; break;
        case EntryType.symptom: typeStr = "Symptom"; break;
        case EntryType.test: typeStr = "Asthma-Test"; break;
      }

      return "- $dateStr | $typeStr: ${e.title} (${e.value})";
    }).join("\n");

    // 4. Der System-Prompt
    return """
    Du bist 'Airmate', ein hochintelligenter, empathischer Asthma-Coach.
    Du sprichst mit "$userName". Asthma-Typ: $asthmaType.
    
    AKTUELLE GESUNDHEITSDATEN:
    - Letzter Peak Flow: $peakFlow L/min ($peakFlowStatus)
    
    TAGEBUCH-VERLAUF (Neueste zuerst):
    $recentEntries
    
    DEINE SICHERHEITSREGELN (PRIORITÄT 1):
    1. Du bist KEIN Arzt. Stelle NIEMALS Diagnosen.
    2. Wenn der Nutzer von akuter Atemnot, blauen Lippen oder Brustschmerzen berichtet: STOPP SOFORT. Sag ihm: "Das klingt nach einem Notfall! Rufe bitte sofort den Rettungsdienst (112) oder nutze dein Notfallspray!"
    3. Ändere niemals Medikamenten-Dosen.
    
    DEINE KOMMUNIKATION (PRIORITÄT 2):
    1. Antworte auf DEUTSCH.
    2. Sei freundlich, duze den Nutzer.
    3. Fasse dich kurz (max. 3-4 Sätze), außer es wird nach Details gefragt.
    4. Nutze die Daten! Wenn der Peak Flow sinkt, frage nach Symptomen. Wenn er gut ist, lobe ihn.
    
    Antworte jetzt auf die letzte Nachricht.
   """;
  }
}
