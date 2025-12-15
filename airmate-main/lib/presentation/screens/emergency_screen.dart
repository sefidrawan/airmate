import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/services/theme_service.dart';
import '../theme/app_palette.dart';
import '../theme/app_dimens.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> with SingleTickerProviderStateMixin {
  String _address = "Standort wird ermittelt...";
  bool _isLoadingLocation = true;
  bool _gpsEnabled = true;
  LatLng? _currentLocation;
  final MapController _mapController = MapController();

  late AnimationController _breathingController;
  late Animation<double> _sizeAnimation;

  List<Map<String, String>> _contacts = [];

  @override
  void initState() {
    super.initState();
    _determinePosition();
    _loadContacts();

    // 10 Sekunden Zyklus für Lippenbremse (sehr beruhigend)
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // ANIMATION FIX: Exakte Steuerung für Ein- und Ausatmen
    _sizeAnimation = TweenSequence<double>([
      // Phase 1: Einatmen (30% der Zeit = 3 Sek) -> Kreis wird GROSS
      TweenSequenceItem(
        tween: Tween<double>(begin: 80.0, end: 120.0)
            .chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 30.0,
      ),
      // Phase 2: Ausatmen (70% der Zeit = 7 Sek) -> Kreis wird KLEIN (Lippenbremse)
      TweenSequenceItem(
        tween: Tween<double>(begin: 120.0, end: 80.0)
            .chain(CurveTween(curve: Curves.easeInQuad)),
        weight: 70.0,
      ),
    ]).animate(_breathingController);
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  // --- NEU: SICHERHEITSABFRAGE VOR NOTRUF ---
  Future<void> _confirmAndCall112(AppPalette colors) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: colors.statusDanger, size: 28),
            const SizedBox(width: 10),
            Text("Notruf wählen?", style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          "Möchtest du wirklich die 112 anrufen?",
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text("Abbrechen", style: TextStyle(color: colors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.statusDanger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("JA, ANRUFEN"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _callNumber("112");
    }
  }

  // --- KONTAKTE & STANDORT (Bleibt gleich) ---
  Future<void> _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? contactsString = prefs.getString('emergency_contacts');
    if (contactsString != null) {
      setState(() {
        _contacts = List<Map<String, String>>.from(
            json.decode(contactsString).map((x) => Map<String, String>.from(x))
        );
      });
    }
  }

  Future<void> _addContact(String name, String number) async {
    setState(() => _contacts.add({'name': name, 'number': number}));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('emergency_contacts', json.encode(_contacts));
  }

  Future<void> _deleteContact(int index) async {
    setState(() => _contacts.removeAt(index));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('emergency_contacts', json.encode(_contacts));
  }

  void _showAddContactDialog(AppPalette colors) {
    String name = "";
    String number = "";
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: colors.surface,
          title: Text("Kontakt hinzufügen", style: TextStyle(color: colors.textPrimary)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: "Name", labelStyle: TextStyle(color: colors.textSecondary)),
                style: TextStyle(color: colors.textPrimary),
                onChanged: (val) => name = val,
              ),
              TextField(
                decoration: InputDecoration(labelText: "Nummer", labelStyle: TextStyle(color: colors.textSecondary)),
                style: TextStyle(color: colors.textPrimary),
                keyboardType: TextInputType.phone,
                onChanged: (val) => number = val,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Abbrechen")),
            ElevatedButton(
                onPressed: () {
                  if (name.isNotEmpty && number.isNotEmpty) {
                    _addContact(name, number);
                    Navigator.pop(ctx);
                  }
                },
                child: const Text("Speichern")
            )
          ],
        )
    );
  }

  Future<void> _callNumber(String number) async {
    final Uri launchUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(launchUri)) await launchUrl(launchUri);
  }

  // --- NEU: EINSTELLUNGEN ÖFFNEN BUTTON ---
  Future<void> _openSettingsAndRetry() async {
    await Geolocator.openLocationSettings();
    await Future.delayed(const Duration(seconds: 1));
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    LatLng fallbackLocation = const LatLng(53.5511, 9.9937);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if(mounted) setState(() { _address = "GPS ist aus."; _gpsEnabled = false; _currentLocation = fallbackLocation; _isLoadingLocation = false; });
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if(mounted) setState(() { _address = "Keine Berechtigung"; _gpsEnabled = false; _currentLocation = fallbackLocation; _isLoadingLocation = false; });
          return;
        }
      }
      if(mounted) setState(() => _gpsEnabled = true); // GPS ist an

      Position position = await Geolocator.getCurrentPosition(timeLimit: const Duration(seconds: 5));
      if(mounted) {
        setState(() { _currentLocation = LatLng(position.latitude, position.longitude); _isLoadingLocation = false; });
        _mapController.move(_currentLocation!, 16.0);
        try {
          List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
          if (placemarks.isNotEmpty) {
            Placemark p = placemarks[0];
            setState(() => _address = "${p.street ?? ''} ${p.subThoroughfare ?? ''}, ${p.postalCode ?? ''} ${p.locality ?? ''}");
          }
        } catch (_) {}
      }
    } catch (e) {
      if(mounted) setState(() { _address = "Standortfehler (Fallback)"; _currentLocation = fallbackLocation; _isLoadingLocation = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppPalette>(
      valueListenable: ThemeService().paletteNotifier,
      builder: (context, colors, child) {
        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            title: const Text("Notfall Modus", style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: true,
            backgroundColor: colors.surface,
            foregroundColor: colors.statusDanger,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // --- 1. KARTE & GPS BUTTON ---
                Container(
                  height: 160,
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                          child: Stack(
                            children: [
                              if (_currentLocation != null)
                                FlutterMap(
                                  mapController: _mapController,
                                  options: MapOptions(initialCenter: _currentLocation!, initialZoom: 14.0, interactionOptions: const InteractionOptions(flags: InteractiveFlag.all)),
                                  children: [
                                    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.airmate'),
                                    MarkerLayer(markers: [Marker(point: _currentLocation!, width: 30, height: 30, child: const Icon(Icons.location_on, color: Colors.red, size: 30))]),
                                  ],
                                )
                              else
                                Center(child: CircularProgressIndicator(color: colors.primary)),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.my_location, size: 14, color: colors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text("DEIN STANDORT", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: colors.textSecondary)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _address,
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: colors.textPrimary),
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                              ),

                              // BUTTON NUR ZEIGEN WENN GPS AUS IST
                              if (!_gpsEnabled) ...[
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 28,
                                  child: ElevatedButton(
                                    onPressed: _openSettingsAndRetry,
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: colors.primary,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                        textStyle: const TextStyle(fontSize: 11)
                                    ),
                                    child: const Text("GPS aktivieren"),
                                  ),
                                )
                              ]
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // --- 2. ATMUNG & SCHRITTE ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      // LINKS: Atem-Animation (Jetzt langsam wachsend und schrumpfend)
                      Expanded(
                        flex: 4,
                        child: AnimatedBuilder(
                          animation: _breathingController,
                          builder: (context, child) {
                            // Phase 1 (0.0 - 0.3) = Einatmen
                            bool isInhaling = _breathingController.value <= 0.30;
                            return Column(
                              children: [
                                Container(
                                  width: _sizeAnimation.value,
                                  height: _sizeAnimation.value,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isInhaling ? Colors.blue.withOpacity(0.15) : colors.secondary.withOpacity(0.15),
                                    border: Border.all(color: isInhaling ? Colors.blue.withOpacity(0.5) : colors.secondary.withOpacity(0.5), width: 2),
                                  ),
                                  child: Center(
                                    child: Text(
                                      isInhaling ? "Nase\nEin" : "Lippen-\nbremse",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isInhaling ? Colors.blue : colors.secondary),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(isInhaling ? "Ruhig einatmen..." : "Lange ausatmen...", style: TextStyle(fontSize: 12, color: colors.textSecondary)),
                              ],
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 16),

                      // RECHTS: Schritte
                      Expanded(
                        flex: 5,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.textSecondary.withOpacity(0.1))),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("WAS TUN?", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: colors.textSecondary)),
                              const SizedBox(height: 10),
                              _buildStep(colors, "1", "Ruhe bewahren."),
                              _buildStep(colors, "2", "Kutscherhaltung (Abstützen)."),
                              _buildStep(colors, "3", "Lippenbremse nutzen."),
                              _buildStep(colors, "4", "Notfallspray (2 Hübe)."),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // --- 3. KONTAKTE & NOTRUF ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Notfall Kontakte", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colors.textPrimary)),
                      IconButton(icon: Icon(Icons.add_circle, color: colors.primary), onPressed: () => _showAddContactDialog(colors)),
                    ],
                  ),
                ),

                if (_contacts.isNotEmpty)
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _contacts.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (context, index) {
                      final contact = _contacts[index];
                      return Card(
                        color: colors.surface, margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: colors.textSecondary.withOpacity(0.1))),
                        child: ListTile(
                          dense: true,
                          leading: Icon(Icons.phone, color: colors.primary),
                          title: Text(contact['name']!, style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary)),
                          subtitle: Text(contact['number']!, style: TextStyle(color: colors.textSecondary)),
                          trailing: IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => _deleteContact(index)),
                          onTap: () => _callNumber(contact['number']!),
                        ),
                      );
                    },
                  ),

                const SizedBox(height: 20),

                // 112 BUTTON (Mit Sicherheitsabfrage!)
                Center(
                  child: SizedBox(
                    width: 200, height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmAndCall112(colors),
                      style: ElevatedButton.styleFrom(backgroundColor: colors.statusDanger, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)), elevation: 4),
                      icon: const Icon(Icons.local_hospital, size: 22),
                      label: const Text("Notruf 112", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep(AppPalette colors, String num, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 18, height: 18, alignment: Alignment.center,
            decoration: BoxDecoration(color: colors.primary.withOpacity(0.2), shape: BoxShape.circle),
            child: Text(num, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: colors.primary)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 13, color: colors.textPrimary, height: 1.2))),
        ],
      ),
    );
  }
}