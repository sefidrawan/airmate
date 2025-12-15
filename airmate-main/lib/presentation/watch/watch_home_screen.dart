import 'package:flutter/material.dart';
import 'package:wear_plus/wear_plus.dart';
import 'watch_peakflow_screen.dart';
import 'watch_symptom_screen.dart';
import 'watch_weather_screen.dart';

class WatchHomeScreen extends StatelessWidget {
  const WatchHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return WatchShape(
      builder: (BuildContext context, WearShape shape, Widget? child) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // Einfacher Platzhalter statt Sync
                  const Text("Hallo User", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),

                  _buildMenuButton(context, "Peak Flow", Icons.speed, Colors.blue,
                          () => Navigator.push(context, MaterialPageRoute(builder: (c) => const WatchPeakFlowScreen()))),

                  const SizedBox(height: 5),
                  _buildMenuButton(context, "Symptome", Icons.sick, Colors.orange,
                          () => Navigator.push(context, MaterialPageRoute(builder: (c) => const WatchSymptomScreen()))),

                  const SizedBox(height: 5),
                  _buildMenuButton(context, "Wetter", Icons.cloud, Colors.white,
                          () => Navigator.push(context, MaterialPageRoute(builder: (c) => const WatchWeatherScreen()))),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuButton(BuildContext context, String text, IconData icon, Color color, VoidCallback onTap) {
    return SizedBox(
      width: 160,
      height: 40,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(text, style: const TextStyle(color: Colors.white, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}