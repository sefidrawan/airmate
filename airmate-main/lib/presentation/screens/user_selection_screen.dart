import 'package:flutter/material.dart';
import '../../data/services/user_service.dart';
import '../../data/services/theme_service.dart';
import '../theme/app_palette.dart';
import '../theme/app_dimens.dart';
import 'main_screen.dart';
import 'onboarding_screen.dart';
import 'dart:io';

class UserSelectionScreen extends StatefulWidget {
  const UserSelectionScreen({super.key});

  @override
  State<UserSelectionScreen> createState() => _UserSelectionScreenState();
}

class _UserSelectionScreenState extends State<UserSelectionScreen> {
  List<String> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final users = await UserService().getAllUsers();
    if (mounted) {
      setState(() {
        _users = users;
        _isLoading = false;
      });
    }
  }

  Future<void> _login(String userName) async {
    await UserService().login(userName);
    // Theme des Nutzers laden (falls du das pro Nutzer speicherst,
    // hier könnte man noch ThemeService().loadTheme() aufrufen)
    if (mounted) {
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen())
      );
    }
  }

  void _createNewUser() {
    Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen())
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppPalette>(
      valueListenable: ThemeService().paletteNotifier,
      builder: (context, colors, child) {
        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.p24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  Text("Willkommen zurück", style: TextStyle(color: colors.textSecondary, fontSize: AppDimens.fontBig)),
                  const SizedBox(height: 8),
                  Text("Wer bist du?", style: TextStyle(color: colors.textPrimary, fontSize: AppDimens.fontHero, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 40),

                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_users.isEmpty)
                    _buildEmptyState(colors)
                  else
                    Expanded(
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: _users.length + 1, // +1 für den "Add" Button
                        itemBuilder: (context, index) {
                          if (index == _users.length) {
                            return _buildAddUserCard(colors);
                          }
                          return _buildUserCard(_users[index], colors);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ... in der _buildUserCard Methode ...

  Widget _buildUserCard(String name, AppPalette colors) {
    return GestureDetector(
      onTap: () => _login(name),
      onLongPress: () => _showDeleteDialog(name),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // HIER IST DIE ÄNDERUNG: FutureBuilder lädt das Bild
            FutureBuilder<String?>(
              future: UserService().getUserImagePath(name), // Wir fragen den Service
              builder: (context, snapshot) {
                // Haben wir einen Pfad UND existiert die Datei?
                if (snapshot.hasData && snapshot.data != null && File(snapshot.data!).existsSync()) {
                  return CircleAvatar(
                    radius: 35,
                    backgroundColor: colors.surface,
                    backgroundImage: FileImage(File(snapshot.data!)), // Zeige das Bild
                  );
                }

                // Fallback: Wenn kein Bild da ist -> Buchstaben anzeigen
                return CircleAvatar(
                  radius: 35,
                  backgroundColor: colors.primary.withOpacity(0.1),
                  child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : "?",
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: colors.primary)
                  ),
                );
              },
            ),

            const SizedBox(height: 16),
            Text(name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colors.textPrimary), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  // NEU: Der Dialog zum Löschen
  void _showDeleteDialog(String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Profil löschen?"),
        content: Text("Möchtest du '$name' und alle Daten unwiderruflich löschen?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Abbrechen"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // Dialog schließen
              await UserService().deleteUser(name); // User löschen
              _loadUsers(); // Liste neu laden
            },
            child: const Text("Löschen", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildAddUserCard(AppPalette colors) {
    return GestureDetector(
      onTap: _createNewUser,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
          border: Border.all(color: colors.textSecondary.withOpacity(0.3), width: 2, style: BorderStyle.solid), // Gestrichelt wäre schöner, aber solid geht auch
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, size: 40, color: colors.textSecondary),
            const SizedBox(height: 12),
            Text("Neu", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: colors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppPalette colors) {
    return Center(
      child: Column(
        children: [
          Icon(Icons.people_outline, size: 80, color: colors.textSecondary.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text("Keine Profile gefunden", style: TextStyle(color: colors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _createNewUser, child: const Text("Profil erstellen"))
        ],
      ),
    );
  }
}