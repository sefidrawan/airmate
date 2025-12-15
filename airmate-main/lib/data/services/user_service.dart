import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static final UserService _instance = UserService._internal();

  factory UserService() => _instance;

  UserService._internal();

  // ---------------------------------------------------------------------------
  // NEUE USER REGISTRIEREN
  // ---------------------------------------------------------------------------
  Future<void> registerUser({
    required String name,
    required String asthmaType,
    required bool isSmoker,
    required String gender,
    required double height,
    required double weight,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Zur Liste der User hinzufügen
    List<String> users = prefs.getStringList('userList') ?? [];
    if (!users.contains(name)) {
      users.add(name);
      await prefs.setStringList('userList', users);
    }

    // 2. Aktiven User setzen
    await prefs.setString('activeUser', name);

    // 3. Daten speichern
    await _saveUserData(name, {
      'asthmaType': asthmaType,
      'isSmoker': isSmoker,
      'gender': gender,
      'height': height,
      'weight': weight,
    });

    // 4. Status setzen
    await prefs.setBool('isLoggedIn', true);
  }

  // ---------------------------------------------------------------------------
  // LOGIN / PROFILE WECHSELN
  // ---------------------------------------------------------------------------
  Future<void> login(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('activeUser', name);
    await prefs.setBool('isLoggedIn', true);
  }

  // ---------------------------------------------------------------------------
  // DATEN ABRUFEN
  // ---------------------------------------------------------------------------
  Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('activeUser') ?? 'Benutzer';

    return {
      'name': name,
      'asthmaType': prefs.getString('${name}_asthmaType') ?? 'Unbekannt',
      'isSmoker': prefs.getBool('${name}_isSmoker') ?? false,
      'gender': prefs.getString('${name}_gender') ?? 'male',
      'height': prefs.getDouble('${name}_height') ?? 0.0,
      'weight': prefs.getDouble('${name}_weight') ?? 0.0,
    };
  }

  // ---------------------------------------------------------------------------
  // LISTE ALLER PROFILE
  // ---------------------------------------------------------------------------
  Future<List<String>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('userList') ?? [];
  }

  Future<String> getActiveUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('activeUser') ?? 'Nutzer';
  }

  // ---------------------------------------------------------------------------
  // STATUS CHECKS
  // ---------------------------------------------------------------------------
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  // --- WICHTIG: DIESE METHODE FEHLTE FÜR MAIN.DART ---
  Future<bool> hasUser() async {
    // Wir nutzen einfach die existierende Logik
    return isLoggedIn();
  }

  // ---------------------------------------------------------------------------
  // LOGOUT
  // ---------------------------------------------------------------------------
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
  }

  // Update Funktion
  Future<void> updateUserProfile({
    required String name,
    required String asthmaType,
    required bool isSmoker,
    required String gender,
    required double height,
    required double weight,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('activeUser', name);

    await _saveUserData(name, {
      'asthmaType': asthmaType,
      'isSmoker': isSmoker,
      'gender': gender,
      'height': height,
      'weight': weight,
    });
  }

  // Helper zum Speichern
  Future<void> _saveUserData(String username, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${username}_asthmaType', data['asthmaType']);
    await prefs.setBool('${username}_isSmoker', data['isSmoker']);
    await prefs.setString('${username}_gender', data['gender']);
    await prefs.setDouble('${username}_height', data['height']);
    await prefs.setDouble('${username}_weight', data['weight']);
  }
}