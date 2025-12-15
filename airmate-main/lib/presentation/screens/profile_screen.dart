import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Services
import '../../data/services/user_service.dart';
import '../../data/services/theme_service.dart';
import '../../data/services/pdf_service.dart'; // Für PDF Export

// Config
import '../../app_config.dart'; // Wichtig für Feature-Flag

// Theme
import '../theme/app_palette.dart';
import '../theme/app_dimens.dart';

// Screens
import 'user_selection_screen.dart';
import 'onboarding_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  String _asthmaType = 'bronchial';
  bool _isSmoker = false;
  String _gender = 'male';
  ColorBlindnessType _selectedTheme = ColorBlindnessType.none;

  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _loadUserData();

    setState(() {
      _selectedTheme = ThemeService().currentType;
    });
  }

  Future<void> _loadUserData() async {
    final data = await UserService().getUserData();
    final imagePath = UserService().profileImageNotifier.value;

    if (mounted) {
      setState(() {
        _nameController.text = data['name'];
        _heightController.text = data['height'].toStringAsFixed(0);
        _weightController.text = data['weight'].toStringAsFixed(1);
        _asthmaType = data['asthmaType'];
        _isSmoker = data['isSmoker'];
        _gender = data['gender'];

        if (imagePath != null && imagePath.isNotEmpty) {
          final file = File(imagePath);
          if (file.existsSync()) {
            _profileImage = file;
          } else {
            _profileImage = null;
          }
        } else {
          _profileImage = null;
        }
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        await UserService().setProfileImage(image.path);
        setState(() {
          _profileImage = File(image.path);
        });
      }
    } catch (e) {
      debugPrint("Fehler beim Bildauswählen: $e");
    }
  }

  void _showImageOptions(BuildContext context, AppPalette colors) {
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),

              ListTile(
                leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: colors.primary.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.photo_library, color: colors.primary)),
                title: Text("Neues Bild wählen", style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage();
                },
              ),

              if (_profileImage != null)
                ListTile(
                  leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: colors.statusDanger.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.delete, color: colors.statusDanger)),
                  title: Text("Bild entfernen", style: TextStyle(color: colors.statusDanger, fontWeight: FontWeight.bold)),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await UserService().removeProfileImage();
                    setState(() {
                      _profileImage = null;
                    });
                  },
                ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    await UserService().registerUser(
      name: _nameController.text,
      gender: _gender,
      height: double.tryParse(_heightController.text) ?? 0,
      weight: double.tryParse(_weightController.text) ?? 0,
      asthmaType: _asthmaType,
      isSmoker: _isSmoker,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Profil gespeichert!"),
          backgroundColor: ThemeService().colors.statusGood,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _logout() async {
    await UserService().clearUser();
    final hasUsers = await UserService().hasAnyUsers();

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (context) => hasUsers
                ? const UserSelectionScreen()
                : const OnboardingScreen()
        ),
            (route) => false,
      );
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
            title: const Text('Profil & Einstellungen'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(color: colors.textPrimary, fontSize: AppDimens.fontBig, fontWeight: FontWeight.bold),
            iconTheme: IconThemeData(color: colors.textPrimary),
            actions: [
              IconButton(
                icon: const Icon(Icons.check_rounded),
                onPressed: _saveProfile,
                tooltip: "Speichern",
              )
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.p24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () => _showImageOptions(context, colors),
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: colors.primary.withOpacity(0.5), width: 3),
                                  boxShadow: [BoxShadow(color: colors.primary.withOpacity(0.2), blurRadius: 10)]
                              ),
                              child: CircleAvatar(
                                radius: 60,
                                backgroundColor: colors.surface,
                                backgroundImage: _profileImage != null
                                    ? FileImage(_profileImage!)
                                    : null,
                                child: _profileImage == null
                                    ? Icon(Icons.person, size: 60, color: colors.primary)
                                    : null,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle, border: Border.all(color: colors.background, width: 2)),
                                child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimens.p12),
                      Text(
                        _nameController.text.isEmpty ? "Benutzer" : _nameController.text,
                        style: TextStyle(fontSize: AppDimens.fontTitle, fontWeight: FontWeight.bold, color: colors.textPrimary),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppDimens.p32),

                _buildSectionHeader("Persönliche Daten", colors),
                _buildCard(colors, [
                  _buildTextField("Name", _nameController, colors),
                  _buildDivider(colors),
                  Row(
                    children: [
                      Expanded(child: _buildTextField("Größe (cm)", _heightController, colors, isNumber: true)),
                      const SizedBox(width: AppDimens.p16),
                      Expanded(child: _buildTextField("Gewicht (kg)", _weightController, colors, isNumber: true)),
                    ],
                  ),
                ]),

                const SizedBox(height: AppDimens.p24),

                _buildSectionHeader("Gesundheit", colors),
                _buildCard(colors, [
                  DropdownButtonFormField<String>(
                    value: _asthmaType,
                    dropdownColor: colors.surface,
                    decoration: _inputDecoration("Asthma Typ", colors),
                    items: const [
                      DropdownMenuItem(value: "allergisch", child: Text("Allergisches Asthma")),
                      DropdownMenuItem(value: "bronchial", child: Text("Asthma Bronchiale")),
                      DropdownMenuItem(value: "gemischt", child: Text("Gemischt / Unsicher")),
                    ],
                    onChanged: (val) => setState(() => _asthmaType = val!),
                    style: TextStyle(color: colors.textPrimary, fontSize: AppDimens.fontBody),
                  ),
                  const SizedBox(height: AppDimens.p16),

                  SwitchListTile(
                    title: Text("Raucher?", style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
                    subtitle: Text("Aktiviert spezifische Tipps", style: TextStyle(color: colors.textSecondary, fontSize: AppDimens.fontSmall)),
                    value: _isSmoker,
                    activeColor: colors.primary,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) => setState(() => _isSmoker = val),
                  ),
                ]),

                const SizedBox(height: AppDimens.p24),

                _buildSectionHeader("App Einstellungen", colors),
                _buildCard(colors, [
                  DropdownButtonFormField<ColorBlindnessType>(
                    value: _selectedTheme,
                    dropdownColor: colors.surface,
                    decoration: _inputDecoration("Farbmodus", colors),
                    items: const [
                      DropdownMenuItem(value: ColorBlindnessType.none, child: Text("Standard (Hell)")),
                      DropdownMenuItem(value: ColorBlindnessType.dark, child: Text("Dunkelmodus 🌙")),
                      DropdownMenuItem(value: ColorBlindnessType.midnight, child: Text("Mitternacht 🌌")),
                      DropdownMenuItem(value: ColorBlindnessType.pink, child: Text("Pink / Rose 🌸")),
                      DropdownMenuItem(value: ColorBlindnessType.forest, child: Text("Wald & Natur 🌲")),
                      DropdownMenuItem(value: ColorBlindnessType.redGreen, child: Text("Rot-Grün Schwäche")),
                      DropdownMenuItem(value: ColorBlindnessType.blueYellow, child: Text("Blau-Gelb Schwäche")),
                      DropdownMenuItem(value: ColorBlindnessType.achromatopsia, child: Text("Monochrom")),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedTheme = val);
                        ThemeService().setType(val);
                      }
                    },
                    style: TextStyle(color: colors.textPrimary, fontSize: AppDimens.fontBody),
                  ),


                  const SizedBox(height: AppDimens.p16),
                  _buildDivider(colors),

                  // --- PDF ARZT BERICHT ---
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: colors.primary.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.picture_as_pdf, color: colors.primary)),
                    title: Text("Arzt-Bericht (PDF)", style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
                    subtitle: Text("Exportieren & Drucken", style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                    trailing: Icon(Icons.chevron_right, color: colors.textSecondary),
                    onTap: () async {
                      showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator()));
                      try {
                        await PdfService().generateAndShowReport();
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Fehler: $e")));
                        }
                      }
                    },
                  ),
                ]),

                const SizedBox(height: AppDimens.p32),

                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: _logout,
                    icon: Icon(Icons.logout, color: colors.statusDanger),
                    label: Text("Abmelden", style: TextStyle(color: colors.statusDanger, fontWeight: FontWeight.bold)),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: colors.statusDanger.withOpacity(0.1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.buttonBorderRadius)),
                    ),
                  ),
                ),

                const SizedBox(height: AppDimens.p40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, AppPalette colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.p12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildCard(AppPalette colors, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.p20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppDimens.cardBorderRadius),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, AppPalette colors, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      inputFormatters: isNumber ? [FilteringTextInputFormatter.digitsOnly] : [],
      style: TextStyle(color: colors.textPrimary),
      decoration: _inputDecoration(label, colors),
    );
  }

  InputDecoration _inputDecoration(String label, AppPalette colors) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: colors.textSecondary),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.withOpacity(0.3))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: colors.primary, width: 2)),
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  Widget _buildDivider(AppPalette colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Divider(color: colors.textSecondary.withOpacity(0.2), height: 1),
    );
  }
}