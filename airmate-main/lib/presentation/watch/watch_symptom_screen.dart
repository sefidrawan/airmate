import 'package:flutter/material.dart';
import '../../data/services/diary_service.dart';
import '../../data/models/diary_entry.dart';

class WatchSymptomScreen extends StatelessWidget {
  const WatchSymptomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Symptom wählen", style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _symptomBtn(context, "Atemnot", Icons.sentiment_very_dissatisfied, Colors.red),
                  _symptomBtn(context, "Husten", Icons.sick, Colors.orange),
                  _symptomBtn(context, "Enge", Icons.compress, Colors.yellow),
                  _symptomBtn(context, "Müde", Icons.bedtime, Colors.blueGrey),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _symptomBtn(BuildContext context, String label, IconData icon, Color color) {
    return GestureDetector(
      onTap: () {
        DiaryService().addEntry(DiaryEntry(
            date: DateTime.now(),
            type: EntryType.symptom,
            title: label,
            value: "Via Watch",
            icon: icon,
            color: color
        ));
        Navigator.pop(context);
      },
      child: Container(
        width: 70, height: 70,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}