import 'dart:async';
import 'dart:convert';
import 'dart:io'; // WICHTIG: Für File Zugriff
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

// Services & Models
import '../../data/services/weather_service.dart';
import '../../data/services/diary_service.dart';
import '../../data/services/user_service.dart';
import '../../data/services/health_intelligence_service.dart';
import '../../data/models/diary_entry.dart';
import '../../data/models/weather_data.dart';
import '../../data/services/theme_service.dart';
import '../../presentation/theme/app_palette.dart';
import '../../presentation/theme/app_dimens.dart';


// Widgets
import '../widgets/airmate_mascot.dart';
import '../widgets/act_test_modal.dart';
import '../widgets/dialog_helpers.dart';
// WICHTIG: Importiere das AdBannerWidget hier
import '../widgets/ad_banner_widget.dart';


// Screens
import 'diary_screen.dart';
import 'profile_screen.dart';
import 'analysis_screen.dart';
import 'map_screen.dart';
import 'ai_coach_screen.dart';

import '../../app_config.dart';

enum RiskLevel { low, medium, high }

class DashboardScreen extends StatefulWidget {
  final Function(int index)? onTabChange;

  const DashboardScreen({
    super.key,
    this.onTabChange,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final WeatherService _weatherService = WeatherService();
  final DiaryService _diaryService = DiaryService();

  Future<WeatherData?>? _weatherFuture;
  String _gpsStatus = "Orte dich...";
  String _userName = "Benutzer";

  int _currentPeakFlow = 420;
  String _lastSymptomStatus = "Keine";

  Timer? _refreshTimer;
  int _currentTipIndex = 0;

  final List<String> _tips = [
    "Lüfte in der Pollensaison am besten spät abends oder nach Regen.",
    "Atme bei kalter Luft immer durch die Nase.",
    "Mund ausspülen nach Kortison-Spray nicht vergessen!",
    "Bei Panik: Lippenbremse anwenden!",
    "Abends Haare waschen entfernt Pollen vor dem Schlafengehen.",
    "Trage dein Notfallspray immer bei dir.",
    "Achte auf Schimmel in der Wohnung.",
  ];

  @override
  void initState() {
    super.initState();
    _refreshData();
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      _loadDataWithLocation();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserName();
    setState(() {
      _currentPeakFlow = _diaryService.getLastPeakFlow();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await _loadDataWithLocation();
    await _loadUserName();
    if (mounted) {
      setState(() {
        _currentPeakFlow = _diaryService.getLastPeakFlow();
        _currentTipIndex = (_currentTipIndex + 1) % _tips.length;
      });
    }
  }

  Future<void> _loadUserName() async {
    final name = await UserService().getActiveUser();
    if (mounted) {
      setState(() {
        _userName = name;
      });
    }
  }

  Future<void> _loadDataWithLocation() async {
    double lat = 53.55;
    double lon = 9.99;

    if (mounted) setState(() { _gpsStatus = "Suche..."; });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
          Position position = await Geolocator.getCurrentPosition(timeLimit: const Duration(seconds: 3));
          lat = position.latitude;
          lon = position.longitude;
          _loadWeather(lat, lon);
          if(mounted) setState(() { _gpsStatus = ""; });
          return;
        }
      }
      throw Exception("GPS nicht verfügbar");
    } catch (e) {
      try {
        final url = Uri.parse('http://ip-api.com/json');
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          lat = data['lat'];
          lon = data['lon'];
        }
      } catch (e2) {
        if(mounted) setState(() { _gpsStatus = "Offline"; });
      }
    }
    _loadWeather(lat, lon);
    if(mounted) setState(() { _gpsStatus = ""; });
  }

  void _loadWeather(double lat, double lon) {
    if (!mounted) return;
    setState(() {
      _weatherFuture = _weatherService.fetchWeather(lat, lon);
    });
  }

  void _navigateToMap() async {
    showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator()));
    double lat = 53.55;
    double lon = 9.99;
    try {
      Position position = await Geolocator.getCurrentPosition(timeLimit: const Duration(seconds: 3));
      lat = position.latitude;
      lon = position.longitude;
    } catch (e) { /* Fallback */ }
    if (!mounted) return;
    Navigator.of(context).pop();
    Navigator.push(context, MaterialPageRoute(builder: (context) => MapScreen(lat: lat, lon: lon)));
  }

  void _nextTip() {
    setState(() {
      _currentTipIndex = (_currentTipIndex + 1) % _tips.length;
    });
  }

  // --- HELPER ---
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Guten Morgen,";
    if (hour < 18) return "Guten Tag,";
    return "Guten Abend,";
  }

  IconData _getWeatherIcon(int code) {
    final hour = DateTime.now().hour;
    final isNight = hour < 6 || hour > 20;
    if (code == 0) return isNight ? Icons.nightlight_round : Icons.wb_sunny_rounded;
    if (code >= 1 && code <= 3) return Icons.cloud_rounded;
    return Icons.wb_cloudy_rounded;
  }

  String _findReasonForDanger(WeatherData data) {
    if (data.aqi > 70) return "Schlechte Luftqualität.";
    if (data.feinstaub > 50) return "Hohe Feinstaubbelastung.";
    if (data.temp > 30) return "Extreme Hitze.";
    if (data.pollenBirke > 50) return "Starker Pollenflug (Birke).";
    if (data.pollenGraeser > 50) return "Starker Pollenflug (Gräser).";
    return "Hohe Umweltbelastung.";
  }

  RiskLevel _getRiskLevel(WeatherData data) {
    if (data.aqi > 70 || data.feinstaub > 50 || data.pollenBirke > 50) return RiskLevel.high;
    if (data.aqi > 40 || data.feinstaub > 25) return RiskLevel.medium;
    return RiskLevel.low;
  }

  RiskLevel _calculateItemRisk({double val = 0, double warn = 999, double danger = 999, double temp = -99, bool isHumidity = false}) {
    if (temp != -99) {
      if (temp > 30 || temp < -5) return RiskLevel.high;
      if (temp > 26 || temp < 0) return RiskLevel.medium;
      return RiskLevel.low;
    }
    if (isHumidity) {
      if (val < 30 || val > 80) return RiskLevel.medium;
      return RiskLevel.low;
    }
    if (val >= danger) return RiskLevel.high;
    if (val >= warn) return RiskLevel.medium;
    return RiskLevel.low;
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeService().colors;

    return Scaffold(
      backgroundColor: colors.background,

      // Floating Action Button for AI Chat
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AiCoachScreen()));
        },
        backgroundColor: colors.primary,
        child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
      ),

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          color: colors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Padding(
                  padding: const EdgeInsets.all(AppDimens.p24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      FutureBuilder<WeatherData?>(
                          future: _weatherFuture,
                          builder: (context, snapshot) {
                            String location = snapshot.hasData ? snapshot.data!.locationName : _gpsStatus;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_getGreeting(), style: TextStyle(fontSize: AppDimens.fontSubTitle, color: colors.textSecondary)),
                                const SizedBox(height: AppDimens.p4),
                                GestureDetector(
                                  onTap: _navigateToMap,
                                  child: Row(
                                    children: [
                                      Icon(Icons.map_outlined, size: AppDimens.iconMedium, color: colors.primary),
                                      const SizedBox(width: AppDimens.p4),
                                      Text(
                                          location,
                                          style: TextStyle(fontSize: AppDimens.fontHero, fontWeight: FontWeight.bold, color: colors.textPrimary, decoration: TextDecoration.underline, decorationColor: colors.primary.withOpacity(0.5))
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }
                      ),

                      // Profile Button
                      _buildHeaderActionBtn(
                          colors,
                          _userName,
                          Icons.person,
                          colors.primary,
                              () async { await Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())); _loadUserName(); }
                      ),
                    ],
                  ),
                ),

                // WEATHER CARD
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimens.p20),
                  child: FutureBuilder<WeatherData?>(
                    future: _weatherFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return _buildLoadingCard();
                      if (snapshot.hasError || !snapshot.hasData) return _buildErrorCard();
                      return _buildSmartWeatherCard(snapshot.data!);
                    },
                  ),
                ),

                const SizedBox(height: AppDimens.p20),

                // INTELLIGENCE CARD
                FutureBuilder<WeatherData?>(
                    future: _weatherFuture,
                    builder: (context, weatherSnapshot) {
                      return ValueListenableBuilder<List<DiaryEntry>>(
                        valueListenable: _diaryService.entriesNotifier,
                        builder: (context, entries, child) {
                          return _buildIntelligentSuccessCard(entries, colors, weatherSnapshot.data);
                        },
                      );
                    }
                ),

                const SizedBox(height: AppDimens.p24),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppDimens.p24),
                    child: Text("Dein Status heute", style: TextStyle(fontSize: AppDimens.fontTitle, fontWeight: FontWeight.bold, color: colors.textPrimary))
                ),
                const SizedBox(height: AppDimens.p12),

                // STATUS CARDS
                _buildStatusOverview(context),

                const SizedBox(height: AppDimens.p24),

                // HISTORY CHART
                _buildPeakFlowHistoryCard(colors),

                const SizedBox(height: AppDimens.p32),
                _buildDailyTipCard(),
                const SizedBox(height: AppDimens.p32),
                _buildActTestButtonCard(context),

                const SizedBox(height: AppDimens.p32),
                const SizedBox(height: AppDimens.p40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildHeaderActionBtn(AppPalette colors, String label, IconData fallbackIcon, Color color, VoidCallback onTap, {bool isProfile = true}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder<String?>(
              valueListenable: UserService().profileImageNotifier,
              builder: (context, imagePath, _) {
                bool showImage = isProfile && imagePath != null && imagePath.isNotEmpty;
                return Container(
                  width: AppDimens.headerIconSize + 12,
                  height: AppDimens.headerIconSize + 12,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                    image: showImage
                        ? DecorationImage(
                      image: FileImage(File(imagePath!)),
                      fit: BoxFit.cover,
                    )
                        : null,
                  ),
                  child: showImage
                      ? null
                      : Icon(fallbackIcon, color: color, size: AppDimens.headerIconSize),
                );
              }
          ),
          const SizedBox(height: AppDimens.p4),
          Container(
            constraints: const BoxConstraints(maxWidth: 60),
            child: Text(label, style: TextStyle(fontSize: AppDimens.fontSmall, fontWeight: FontWeight.bold, color: colors.textPrimary), overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, maxLines: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildIntelligentSuccessCard(List<DiaryEntry> entries, AppPalette colors, WeatherData? weatherData) {
    final insight = HealthIntelligenceService().analyze(
        weather: weatherData,
        entries: entries
    );

    Color bgColor = colors.primary.withOpacity(0.08);
    Color iconColor = colors.primary;
    Color borderColor = colors.primary.withOpacity(0.2);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimens.p20),
      padding: const EdgeInsets.all(AppDimens.p16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimens.p8),
            decoration: BoxDecoration(color: iconColor.withOpacity(0.15), shape: BoxShape.circle),
            child: Icon(insight.icon, color: iconColor, size: AppDimens.iconLarge),
          ),
          const SizedBox(width: AppDimens.p16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.title, style: TextStyle(fontSize: AppDimens.fontSubTitle, fontWeight: FontWeight.bold, color: colors.textPrimary)),
                const SizedBox(height: 4),
                Text(
                    insight.message,
                    style: TextStyle(fontSize: AppDimens.fontBody, color: colors.textSecondary, height: 1.4)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartWeatherCard(WeatherData data) {
    final colors = ThemeService().colors;
    Color gradientStart = colors.riskLowStart;
    Color gradientEnd = colors.riskLowEnd;
    Color baseTextColor = colors.textInverse;

    String mainMessage = "Gute Bedingungen";
    String subMessage = "Ideales Wetter.";
    final risk = _getRiskLevel(data);

    if (risk == RiskLevel.medium) {
      mainMessage = "Leichte Belastung";
      subMessage = "Behalte deine Symptome im Blick.";
    } else if (risk == RiskLevel.high) {
      mainMessage = "Achtung: Belastung!";
      subMessage = _findReasonForDanger(data);
    }

    List<Widget> pollenWidgets = [];
    Widget buildPollen(String name, double val) {
      Color pollenColor = baseTextColor;
      if (val > 50) pollenColor = colors.statusDanger;
      else if (val > 10) pollenColor = colors.statusWarning;

      return Padding(
        padding: const EdgeInsets.only(right: 12.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.grain, size: 14, color: pollenColor),
            const SizedBox(width: 4),
            Text("$name (${val.toInt()})", style: TextStyle(color: pollenColor, fontWeight: FontWeight.bold, fontSize: AppDimens.fontBody)),
          ],
        ),
      );
    }

    if (data.pollenBirke > 0) pollenWidgets.add(buildPollen("Birke", data.pollenBirke));
    if (data.pollenGraeser > 0) pollenWidgets.add(buildPollen("Gräser", data.pollenGraeser));
    if (data.pollenErle > 0) pollenWidgets.add(buildPollen("Erle", data.pollenErle));
    if (data.pollenBeifuss > 0) pollenWidgets.add(buildPollen("Beifuß", data.pollenBeifuss));
    if (data.pollenAmbrosia > 0) pollenWidgets.add(buildPollen("Ambrosia", data.pollenAmbrosia));

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [gradientStart, gradientEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
        boxShadow: [BoxShadow(color: gradientStart.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimens.p24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(mainMessage, style: TextStyle(color: baseTextColor, fontSize: AppDimens.fontBig, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subMessage, style: TextStyle(color: baseTextColor.withOpacity(0.9), fontSize: AppDimens.fontNormal))
                  ])),
                  Icon(_getWeatherIcon(data.weatherCode), color: baseTextColor, size: AppDimens.iconHuge),
                ]),
                const SizedBox(height: AppDimens.p20),

                Wrap(spacing: AppDimens.p12, runSpacing: AppDimens.p12, children: [
                  _buildDetailBadge("Temperatur", "${data.temp.toStringAsFixed(1)}°C", Icons.thermostat, _getMetricColor(_calculateItemRisk(temp: data.temp), colors, baseTextColor)),
                  _buildDetailBadge("Luftqualität", "${data.aqi} AQI", Icons.air, _getMetricColor(_calculateItemRisk(val: data.aqi.toDouble(), warn: 40, danger: 70), colors, baseTextColor)),
                  _buildDetailBadge("Luftfeuchte", "${data.humidity}%", Icons.water_drop, _getMetricColor(_calculateItemRisk(temp: -99, val: data.humidity.toDouble(), isHumidity: true), colors, baseTextColor)),
                  _buildDetailBadge("Feinstaub", "${data.feinstaub.toInt()} µg/m³", Icons.filter_alt, _getMetricColor(_calculateItemRisk(val: data.feinstaub, warn: 25, danger: 50), colors, baseTextColor)),
                ]),
              ],
            ),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.p24, vertical: AppDimens.p12),
            decoration: BoxDecoration(
              color: baseTextColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(AppDimens.cardBorderRadius), bottomRight: Radius.circular(AppDimens.cardBorderRadius)),
            ),
            child: Row(
              children: [
                Icon(pollenWidgets.isEmpty ? Icons.spa : Icons.warning_amber_rounded, color: baseTextColor, size: AppDimens.iconMedium),
                const SizedBox(width: AppDimens.p12),
                Expanded(
                  child: pollenWidgets.isEmpty
                      ? Text("Keine Pollenbelastung", style: TextStyle(color: baseTextColor, fontWeight: FontWeight.bold, fontSize: AppDimens.fontBody))
                      : SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: pollenWidgets)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getMetricColor(RiskLevel risk, AppPalette colors, Color fallback) {
    if (risk == RiskLevel.high) return colors.statusDanger;
    if (risk == RiskLevel.medium) return colors.statusWarning;
    return fallback;
  }

  Widget _buildDetailBadge(String label, String value, IconData icon, Color itemColor) {
    bool isWarning = itemColor != Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.p12, vertical: 6),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(AppDimens.badgeBorderRadius), border: isWarning ? Border.all(color: itemColor.withOpacity(0.6), width: 1.5) : null),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 14, color: itemColor), const SizedBox(width: 6), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: AppDimens.fontTiny, color: Colors.white70)), Text(value, style: TextStyle(fontSize: AppDimens.fontBody, fontWeight: FontWeight.bold, color: itemColor))])]),
    );
  }

  Widget _buildStatusOverview(BuildContext context) {
    final colors = ThemeService().colors;
    Color symptomColor = colors.statusGood;
    if (_lastSymptomStatus != "Keine" && _lastSymptomStatus.length > 1) symptomColor = colors.statusWarning;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.p20),
      child: Row(children: [
        Expanded(child: _buildStatusCard("Peak Flow", "$_currentPeakFlow", Icons.speed, colors.primary.withOpacity(0.1), colors.primary, () { DialogHelpers.showPeakFlowDialog(context, (value, zone, color) { setState(() => _currentPeakFlow = value); _diaryService.addEntry(DiaryEntry(date: DateTime.now(), type: EntryType.peakFlow, title: "Peak Flow: $value", value: zone, icon: Icons.speed, color: color)); }); }, onLongPress: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AnalysisScreen())))),

        const SizedBox(width: AppDimens.p12),

        Expanded(child: _buildStatusCard(
            "Wissen",
            "Tipps",
            Icons.school,
            colors.secondary.withOpacity(0.1),
            colors.secondary,
                () {
              if (widget.onTabChange != null) {
                widget.onTabChange!(1);
              }
            }
        )),

        const SizedBox(width: AppDimens.p12),

        Expanded(child: _buildStatusCard("Symptome", _lastSymptomStatus, _lastSymptomStatus == "Keine" ? Icons.sentiment_satisfied : Icons.sentiment_dissatisfied, symptomColor.withOpacity(0.1), symptomColor, () { DialogHelpers.showSymptomDialog(context, (title, value, severity) { setState(() => _lastSymptomStatus = title.contains(",") ? "Mehrere" : title); _diaryService.addEntry(DiaryEntry(date: DateTime.now(), type: EntryType.symptom, title: title, value: value, icon: Icons.sick_outlined, color: Colors.orange)); }); })),
      ]),
    );
  }

  Widget _buildPeakFlowHistoryCard(AppPalette colors) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const AnalysisScreen()));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.p20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Dein Verlauf (7 Tage)", style: TextStyle(fontSize: AppDimens.fontTitle, fontWeight: FontWeight.bold, color: colors.textPrimary)),
                Row(
                  children: [
                    Text("Details", style: TextStyle(fontSize: 12, color: colors.primary, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios_rounded, size: 14, color: colors.primary),
                  ],
                )
              ],
            ),
            const SizedBox(height: AppDimens.p12),
            Container(
              height: 180,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(AppDimens.p16, 24, AppDimens.p16, AppDimens.p16),
              decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]
              ),
              child: ValueListenableBuilder<List<DiaryEntry>>(
                  valueListenable: _diaryService.entriesNotifier,
                  builder: (context, entries, _) {
                    final peakFlows = entries.where((e) => e.type == EntryType.peakFlow).toList();
                    peakFlows.sort((a, b) => a.date.compareTo(b.date));

                    final recentFlows = peakFlows.length > 7 ? peakFlows.sublist(peakFlows.length - 7) : peakFlows;

                    if (recentFlows.isEmpty) {
                      return Center(child: Text("Noch keine Messungen", style: TextStyle(color: colors.textSecondary)));
                    }

                    List<int> values = recentFlows.map((e) {
                      return int.tryParse(e.title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                    }).toList();

                    return CustomPaint(
                      painter: _TrendPainter(values, colors),
                      child: Container(),
                    );
                  }
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, String value, IconData icon, Color bgColor, Color iconColor, VoidCallback onTap, {VoidCallback? onLongPress}) {
    final colors = ThemeService().colors;
    return GestureDetector(
      onTap: onTap, onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.p16, horizontal: AppDimens.p12),
        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(AppDimens.buttonBorderRadius), border: Border.all(color: Colors.grey.withOpacity(0.2)), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]),
        child: Column(children: [Container(padding: const EdgeInsets.all(AppDimens.p8), decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle), child: Icon(icon, color: iconColor, size: AppDimens.iconMedium)), const SizedBox(height: AppDimens.p12), Text(value, style: TextStyle(fontSize: AppDimens.fontTitle, fontWeight: FontWeight.bold, color: colors.textPrimary)), const SizedBox(height: AppDimens.p4), Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 11))]),
      ),
    );
  }

  Widget _buildDailyTipCard() {
    final colors = ThemeService().colors;
    return Container(margin: const EdgeInsets.symmetric(horizontal: AppDimens.p20), padding: const EdgeInsets.all(AppDimens.p20), decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius), border: Border.all(color: colors.secondary.withOpacity(0.3)), boxShadow: [BoxShadow(color: colors.secondary.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))]), child: Column(children: [Row(children: [Icon(Icons.lightbulb, color: colors.statusWarning, size: AppDimens.iconLarge), const SizedBox(width: AppDimens.p8), Text("Airmate rät:", style: TextStyle(fontSize: AppDimens.fontSubTitle, fontWeight: FontWeight.bold, color: colors.textPrimary)), const Spacer(), IconButton(icon: Icon(Icons.refresh, color: colors.textSecondary), onPressed: _nextTip)]), const SizedBox(height: AppDimens.p16), Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const AirmateMascot(size: 110), const SizedBox(width: AppDimens.p16), Expanded(child: Text(_tips[_currentTipIndex], style: TextStyle(fontSize: 15, height: 1.5, color: colors.textSecondary)))])]));
  }

  Widget _buildActTestButtonCard(BuildContext context) {
    final colors = ThemeService().colors;
    return GestureDetector(onTap: () { showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (context) => ActTestModal(onSave: (s, t, c) { _diaryService.addEntry(DiaryEntry(date: DateTime.now(), type: EntryType.test, title: "ACT: $s", value: t, icon: Icons.assignment_turned_in, color: c)); })); }, child: Container(margin: const EdgeInsets.symmetric(horizontal: AppDimens.p20), padding: const EdgeInsets.all(AppDimens.p24), decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius), border: Border.all(color: colors.statusGood.withOpacity(0.5), width: 2), boxShadow: [BoxShadow(color: colors.statusGood.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))]), child: Row(children: [Container(padding: const EdgeInsets.all(AppDimens.p12), decoration: BoxDecoration(color: colors.statusGood.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.assignment_turned_in_outlined, size: AppDimens.iconXLarge, color: colors.statusGood)), const SizedBox(width: AppDimens.p16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Asthma Kontroll Test", style: TextStyle(fontSize: AppDimens.fontTitle, fontWeight: FontWeight.bold, color: colors.textPrimary)), const SizedBox(height: AppDimens.p4), Text("Teste deinen Status.", style: TextStyle(color: colors.textSecondary))])), Icon(Icons.arrow_forward_ios_rounded, size: AppDimens.iconMedium, color: colors.statusGood)])));
  }

  Widget _buildLoadingCard() => Container(height: 200, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius)), child: const Center(child: CircularProgressIndicator()));
  Widget _buildErrorCard() => Container(height: 200, decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius)), child: Center(child: TextButton(onPressed: _loadDataWithLocation, child: const Text("Fehler - Neu laden", style: TextStyle(color: Colors.red)))));
}

class _TrendPainter extends CustomPainter {
  final List<int> values;
  final AppPalette colors;

  _TrendPainter(this.values, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final paint = Paint()
      ..color = colors.primary.withOpacity(0.5)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    final double drawingHeight = size.height * 0.8;
    final double topPadding = size.height * 0.1;

    final double spacing = size.width / (values.length > 1 ? values.length - 1 : 1);
    final double maxVal = 800;

    List<Offset> points = [];
    for (int i = 0; i < values.length; i++) {
      final double x = i * spacing;
      final double normalizedY = 1 - (values[i] / maxVal);
      final double y = topPadding + (normalizedY * drawingHeight);
      points.add(Offset(x, y));
    }

    if (points.isNotEmpty) {
      path.moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        final p0 = points[i - 1];
        final p1 = points[i];
        path.cubicTo(p0.dx + spacing / 2, p0.dy, p1.dx - spacing / 2, p1.dy, p1.dx, p1.dy);
      }
      canvas.drawPath(path, paint);
    }

    if (points.isNotEmpty) {
      final fillPath = Path.from(path);
      fillPath.lineTo(points.last.dx, size.height);
      fillPath.lineTo(0, size.height);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          colors: [colors.primary.withOpacity(0.2), colors.primary.withOpacity(0.0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;

      canvas.drawPath(fillPath, fillPaint);
    }

    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      final val = values[i];

      final circlePaint = Paint()..style = PaintingStyle.fill;
      if (val < 350) circlePaint.color = colors.statusDanger;
      else if (val < 450) circlePaint.color = colors.statusWarning;
      else circlePaint.color = colors.statusGood;

      canvas.drawCircle(point, 6, Paint()..color = colors.surface);
      canvas.drawCircle(point, 4, circlePaint);

      final textSpan = TextSpan(
        text: val.toString(),
        style: TextStyle(color: colors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
      );

      final textPainter = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
      textPainter.layout();
      final textOffset = Offset(point.dx - (textPainter.width / 2), point.dy - 20);
      textPainter.paint(canvas, textOffset);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}