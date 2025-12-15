import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Services
import 'data/services/user_service.dart';
import 'data/services/theme_service.dart';
import 'presentation/theme/app_palette.dart';

// Screens - Mobile
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/onboarding_screen.dart';

// Screens - Watch (WICHTIG)
import 'presentation/watch/watch_home_screen.dart';

void main() async {
  // Wichtig für Services vor dem Start
  WidgetsFlutterBinding.ensureInitialized();

  // App starten
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Wir hören auf Theme-Änderungen (für Farben)
    return ValueListenableBuilder<AppPalette>(
        valueListenable: ThemeService().paletteNotifier,
        builder: (context, palette, child) {
          return MaterialApp(
            title: 'Airmate',
            debugShowCheckedModeBanner: false,

            // Basis-Theme Design
            theme: ThemeData(
              primaryColor: palette.primary,
              scaffoldBackgroundColor: palette.background,
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                  seedColor: palette.primary,
                  primary: palette.primary,
                  background: palette.background
              ),
            ),

            // HIER IST DIE LOGIK-WEICHE
            home: Builder(
              builder: (context) {
                // 1. Bildschirmbreite messen
                final double width = MediaQuery.of(context).size.width;

                // 2. Entscheidung: Uhr oder Handy?
                // Die meisten WearOS Uhren sind kleiner als 250px-300px
                if (width < 300) {
                  // --> Es ist eine UHR
                  return const WatchHomeScreen();
                }

                // --> Es ist ein HANDY (oder Tablet/Desktop)
                // Prüfen, ob der User schon eingeloggt ist
                return FutureBuilder<bool>(
                  future: UserService().hasUser(),
                  builder: (context, snapshot) {
                    // Warten auf Check...
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Scaffold(
                        backgroundColor: Colors.white,
                        body: Center(child: CircularProgressIndicator()),
                      );
                    }

                    // Wenn User existiert -> Dashboard
                    if (snapshot.hasData && snapshot.data == true) {
                      return const DashboardScreen();
                    }

                    // Sonst -> Onboarding
                    return const OnboardingScreen();
                  },
                );
              },
            ),
          );
        }
    );
  }
}