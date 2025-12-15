import 'package:flutter/material.dart';
import '../../data/services/user_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/diary_service.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';
import 'main_screen.dart';
import 'onboarding_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final UserService _userService = UserService();
  List<String> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    // 1. Auto-Login prüfen
    final bool autoLogged = await _userService.tryAutoLogin();
    if (autoLogged) {
      if (!mounted) return;
      _enterApp();
      return;
    }

    // 2. Liste aller Nutzer laden
    final users = await _userService.getAllUsers();
    if (mounted) {
      setState(() {
        _users = users;
        _isLoading = false;
      });
    }
  }

  void _login(String name) async {
    setState(() => _isLoading = true);
    await _userService.login(name);
    _enterApp();
  }

  void _enterApp() {
    // Services neu laden (wichtig bei Benutzerwechsel!)
    // Da wir keine explizite reload() Methode haben, verlassen wir uns darauf,
    // dass die Screens beim Bauen ihre Daten frisch holen.
    // Ein Reset des ValueNotifiers hilft für die UI:
    DiaryService().entriesNotifier.value = [];

    // Optional: Theme laden, falls gespeichert
    // ThemeService().loadTheme();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
  }

  void _createNewProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const OnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppPalette>(
        valueListenable: ThemeService().paletteNotifier,
        builder: (context, colors, child) {
          if (_isLoading) {
            return Scaffold(
              backgroundColor: colors.background,
              body: Center(child: CircularProgressIndicator(color: colors.primary)),
            );
          }

          return Scaffold(
            backgroundColor: colors.background,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppDimens.p32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    Icon(Icons.people_alt_rounded, size: 50, color: colors.primary),
                    const SizedBox(height: 20),
                    Text(
                        "Wer bist du?",
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: colors.textPrimary)
                    ),
                    const SizedBox(height: 10),
                    Text(
                        "Wähle dein Profil oder erstelle ein neues.",
                        style: TextStyle(fontSize: 16, color: colors.textSecondary)
                    ),
                    const SizedBox(height: 40),

                    Expanded(
                      child: _users.isEmpty
                          ? _buildEmptyState(colors)
                          : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16
                        ),
                        itemCount: _users.length + 1, // +1 für den "Neu" Button
                        itemBuilder: (context, index) {
                          if (index == _users.length) return _buildAddCard(colors);
                          return _buildUserCard(_users[index], colors);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
    );
  }

  Widget _buildUserCard(String name, AppPalette colors) {
    return GestureDetector(
      onTap: () => _login(name),
      child: Container(
        decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.primary.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 4)
              )
            ]
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: colors.primary.withOpacity(0.1),
              child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : "?",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colors.primary)
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colors.textPrimary),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddCard(AppPalette colors) {
    return GestureDetector(
      onTap: _createNewProfile,
      child: Container(
        decoration: BoxDecoration(
          color: colors.background, // Etwas dunkler/anders als die normalen Karten
          borderRadius: BorderRadius.circular(20),
          // FIX: BorderStyle.solid statt dashed
          border: Border.all(
              color: colors.textSecondary.withOpacity(0.3),
              style: BorderStyle.solid,
              width: 1.5
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 40, color: colors.textSecondary),
            const SizedBox(height: 8),
            Text("Neu", style: TextStyle(color: colors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppPalette colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined, size: 60, color: colors.textSecondary.withOpacity(0.3)),
          const SizedBox(height: 20),
          Text("Noch keine Benutzer.", style: TextStyle(color: colors.textSecondary)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _createNewProfile,
            icon: const Icon(Icons.add),
            label: const Text("Erstes Profil erstellen"),
            style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.textInverse,
                padding: const EdgeInsets.all(20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
            ),
          ),
        ],
      ),
    );
  }
}