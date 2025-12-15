import 'package:flutter/material.dart';
import '../../data/services/weather_service.dart';
import '../../data/models/weather_data.dart';

class WatchWeatherScreen extends StatelessWidget {
  const WatchWeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<WeatherData?>(
        // Wir nehmen hier einfach feste Koordinaten oder die letzte bekannte Position
        // Auf der Watch ist GPS oft langsam, daher besser cachen.
        future: WeatherService().fetchWeather(53.55, 9.99),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.blue));

          final data = snapshot.data!;
          // Ampel-Farbe berechnen
          Color statusColor = Colors.green;
          String statusText = "OK";

          if (data.pollenGraeser > 20 || data.aqi > 50) {
            statusColor = Colors.red;
            statusText = "Achtung";
          } else if (data.pollenGraeser > 5 || data.aqi > 30) {
            statusColor = Colors.orange;
            statusText = "Mittel";
          }

          return Center(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                  gradient: RadialGradient(
                      colors: [statusColor.withOpacity(0.3), Colors.black],
                      radius: 0.8
                  )
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud, color: statusColor, size: 30),
                  const SizedBox(height: 4),
                  Text("${data.temp.toStringAsFixed(1)}°C", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text("Luft: $statusText", style: TextStyle(color: statusColor, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text("Pollen: ${data.pollenGraeser.toInt()}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}