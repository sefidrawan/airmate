import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'; // Wichtig: Version 8+
import 'package:latlong2/latlong.dart';
import '../../data/services/theme_service.dart';
import '../theme/app_palette.dart';

class MapScreen extends StatefulWidget {
  final double lat;
  final double lon;

  const MapScreen({super.key, required this.lat, required this.lon});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppPalette>(
      valueListenable: ThemeService().paletteNotifier,
      builder: (context, colors, child) {
        return Scaffold(
          extendBodyBehindAppBar: true, // Karte geht unter die AppBar
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colors.surface.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          body: FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(widget.lat, widget.lon), // WICHTIG: v8 Syntax
              initialZoom: 13.0,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.airmate',
                // backgroundColor wurde in v8 entfernt -> Gelöscht
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(widget.lat, widget.lon),
                    width: 80,
                    height: 80,
                    child: Icon(
                      Icons.location_on,
                      color: colors.statusDanger,
                      size: 40,
                    ),
                  ),
                ],
              ),
              // Kleiner Copyright Hinweis (Pflicht bei OSM)
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}