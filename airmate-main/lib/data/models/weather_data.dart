class WeatherData {
  final String locationName;
  final double temp;
  final int weatherCode;
  final int aqi;
  final int humidity;
  final double feinstaub; // PM2.5

  // Pollen
  final double pollenBirke;
  final double pollenGraeser;
  final double pollenErle;
  final double pollenBeifuss;
  final double pollenAmbrosia;

  WeatherData({
    required this.locationName,
    required this.temp,
    required this.weatherCode,
    required this.aqi,
    required this.humidity,
    required this.feinstaub,
    required this.pollenBirke,
    required this.pollenGraeser,
    required this.pollenErle,
    required this.pollenBeifuss,
    required this.pollenAmbrosia,
  });
}