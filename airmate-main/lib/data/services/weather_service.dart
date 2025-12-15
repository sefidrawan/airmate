import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_data.dart';

class WeatherService {
  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal();

  // Die Haupt-Funktion
  Future<WeatherData?> fetchWeather(double lat, double lon) async {
    try {
      // 1. Wetterdaten laden (Open-Meteo)
      // Wir fügen &hourly=relativehumidity_2m hinzu, um die Feuchtigkeit zu bekommen
      final String weatherUrl = 'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current_weather=true&hourly=relativehumidity_2m';
      final weatherResponse = await http.get(Uri.parse(weatherUrl));

      // 2. Stadtnamen laden (Reverse Geocoding via OpenStreetMap Nominatim)
      // Das wandelt Koordinaten (z.B. 52.52, 13.41) in "Berlin" um.
      String locationName = "Mein Standort";
      try {
        final String geoUrl = 'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon&zoom=12&addressdetails=1';
        // WICHTIG: User-Agent Header ist Pflicht bei OSM
        final geoResponse = await http.get(Uri.parse(geoUrl), headers: {'User-Agent': 'AirmateApp/1.0'});

        if (geoResponse.statusCode == 200) {
          final geoData = json.decode(geoResponse.body);
          final address = geoData['address'];

          // Wir suchen den passendsten Namen (Stadt, Dorf, Gemeinde...)
          locationName = address['city'] ??
              address['town'] ??
              address['village'] ??
              address['suburb'] ??
              address['county'] ??
              "Unbekannter Ort";
        }
      } catch (e) {
        print("Geocoding Fehler: $e");
        // Fallback, falls der Ort nicht geladen werden kann
      }

      if (weatherResponse.statusCode == 200) {
        final data = json.decode(weatherResponse.body);
        final current = data['current_weather'];

        // Luftfeuchtigkeit aus den stündlichen Daten extrahieren (aktuellste Stunde)
        int humidity = 50; // Standardwert
        if (data['hourly'] != null && data['hourly']['relativehumidity_2m'] != null) {
          List humList = data['hourly']['relativehumidity_2m'];
          // Wir nehmen einfach den aktuellen Wert (entspricht der aktuellen Stunde ca.)
          final hourIndex = DateTime.now().hour;
          if (hourIndex < humList.length) {
            humidity = humList[hourIndex];
          }
        }

        return WeatherData(
          locationName: locationName, // Hier steht jetzt der echte Name!
          temp: current['temperature'].toDouble(),
          weatherCode: current['weathercode'],

          // Simulierte Umweltwerte (dafür bräuchte man separate APIs)
          aqi: 20,
          humidity: humidity,
          feinstaub: 12.5,
          pollenBirke: 5.0,
          pollenGraeser: 20.0,
          pollenErle: 0.0,
          pollenBeifuss: 0.0,
          pollenAmbrosia: 0.0,
        );
      }
    } catch (e) {
      print("Wetter Service Error: $e");
    }
    return null;
  }

  // Alte Methode für Kompatibilität
  Future<Map<String, dynamic>> ladeWetter() async {
    return {};
  }
}