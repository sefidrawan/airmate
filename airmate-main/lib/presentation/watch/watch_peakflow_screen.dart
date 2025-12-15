import 'package:flutter/material.dart';
import '../../data/services/diary_service.dart';
import '../../data/models/diary_entry.dart';

class WatchPeakFlowScreen extends StatefulWidget {
  const WatchPeakFlowScreen({super.key});

  @override
  State<WatchPeakFlowScreen> createState() => _WatchPeakFlowScreenState();
}

class _WatchPeakFlowScreenState extends State<WatchPeakFlowScreen> {
  int _value = 450; // Standardwert

  void _save() {
    DiaryService().addEntry(DiaryEntry(
        date: DateTime.now(),
        type: EntryType.peakFlow,
        title: "Watch Eintrag",
        value: "$_value L/min",
        icon: Icons.watch,
        color: Colors.blue
    ));

    // Feedback zeigen und schließen
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gespeichert!"), duration: Duration(seconds: 1)));
    Future.delayed(const Duration(seconds: 1), () => Navigator.pop(context));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Peak Flow", style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 5),
            Text("$_value", style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            const Text("L/min", style: TextStyle(color: Colors.blue, fontSize: 12)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _roundBtn(Icons.remove, () => setState(() => _value -= 10)),
                const SizedBox(width: 16),
                _roundBtn(Icons.add, () => setState(() => _value += 10)),
              ],
            ),
            const SizedBox(height: 10),
            IconButton(
              icon: const Icon(Icons.check_circle, color: Colors.green, size: 40),
              onPressed: _save,
            )
          ],
        ),
      ),
    );
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: Colors.grey[800], shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}