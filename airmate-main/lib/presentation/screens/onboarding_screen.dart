import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main_screen.dart';
import '../widgets/airmate_mascot.dart';
import '../../data/services/user_service.dart';
import '../../data/services/theme_service.dart';
import '../theme/app_palette.dart';
import '../theme/app_dimens.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // --- DATEN ---
  String _name = '';
  String _gender = '';
  String _height = '';
  String _weight = '';
  String _age = '';
  String _asthmaType = '';
  bool? _isSmoker;

  // Initialwert wird in initState überschrieben
  ColorBlindnessType _colorType = ColorBlindnessType.none;

  @override
  void initState() {
    super.initState();
    // FIX 1: Wir holen uns das TATSÄCHLICH gerade aktive Theme
    // Damit stimmt der Haken mit der Farbe überein.
    _colorType = ThemeService().currentType;
  }

  @override
  Widget build(BuildContext context) {
    // Fortschrittsanzeige (6 Seiten)
    double progress = (_currentPage + 1) / 6;

    return ValueListenableBuilder<AppPalette>(
        valueListenable: ThemeService().paletteNotifier,
        builder: (context, colors, child) {
          return Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: colors.background,
            body: Stack(
              children: [
                SafeArea(
                  child: Column(
                    children: [
                      // HEADER (Progress Bar)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: colors.surface,
                                  valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                                  minHeight: 6,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              "${_currentPage + 1}/6",
                              style: TextStyle(color: colors.textSecondary, fontWeight: FontWeight.bold),
                            )
                          ],
                        ),
                      ),

                      // PAGE VIEW
                      Expanded(
                        child: PageView(
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(), // Wischen deaktivieren
                          onPageChanged: (index) => setState(() => _currentPage = index),
                          children: [
                            _buildResponsivePage(_buildPage1Intro(colors)),
                            _buildResponsivePage(_buildPage2ThemeCheck(colors)),
                            _buildResponsivePage(_buildPage3Name(colors)),
                            _buildResponsivePage(_buildPage4BodyStats(colors)),
                            _buildResponsivePage(_buildPage5AsthmaType(colors)),
                            _buildResponsivePage(_buildPage6Lifestyle(colors)),
                          ],
                        ),
                      ),

                      // FOOTER NAVIGATION
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _currentPage > 0
                                ? TextButton(
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut,
                                );
                              },
                              child: Text("Zurück", style: TextStyle(color: colors.textSecondary)),
                            )
                                : const SizedBox.shrink(),

                            FloatingActionButton.extended(
                              onPressed: _handleNext,
                              backgroundColor: colors.primary,
                              elevation: 4,
                              label: Text(
                                _currentPage == 5 ? "Starten" : "Weiter",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colors.textInverse),
                              ),
                              icon: Icon(_currentPage == 5 ? Icons.check : Icons.arrow_forward, color: colors.textInverse),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
    );
  }

  Widget _buildResponsivePage(Widget content) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 50),
            child: IntrinsicHeight(child: content),
          ),
        );
      },
    );
  }

  // --- LOGIK ---
  void _handleNext() async {
    FocusScope.of(context).unfocus();

    // Validierung
    if (_currentPage == 2 && _name.isEmpty) {
      _showError("Bitte verrate uns deinen Namen.");
      return;
    }
    if (_currentPage == 3 && (_gender.isEmpty || _height.isEmpty || _weight.isEmpty || _age.isEmpty)) {
      _showError("Bitte fülle alle Felder aus.");
      return;
    }
    if (_currentPage == 4 && _asthmaType.isEmpty) {
      _showError("Bitte wähle einen Typ aus.");
      return;
    }
    if (_currentPage == 5 && _isSmoker == null) {
      _showError("Bitte wähle eine Option.");
      return;
    }

    if (_currentPage < 5) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // ABSCHLUSS: Speichern
      await UserService().registerUser(
        name: _name,
        gender: _gender,
        height: double.tryParse(_height) ?? 175.0,
        weight: double.tryParse(_weight) ?? 70.0,
        age: int.tryParse(_age) ?? 30,
        asthmaType: _asthmaType,
        isSmoker: _isSmoker ?? false,
      );

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const MainScreen()),
            (route) => false,
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  // --- SEITEN INHALTE ---

  Widget _buildPage1Intro(AppPalette colors) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        const AirmateMascot(size: 100),
        const SizedBox(height: 40),
        Text("Hallo bei\nAirmate.", textAlign: TextAlign.center, style: _getHeaderStyle(colors)),
        const SizedBox(height: 20),
        Text("Dein persönlicher Begleiter für freies Atmen.", textAlign: TextAlign.center, style: TextStyle(fontSize: 18, height: 1.5, color: colors.textSecondary)),
        const Spacer(),
      ],
    );
  }

  Widget _buildPage2ThemeCheck(AppPalette colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Dein Design", style: _getHeaderStyle(colors)),
        const SizedBox(height: 12),
        Text("Wähle das Aussehen der App.", style: TextStyle(color: colors.textSecondary, fontSize: 16)),
        const SizedBox(height: 32),

        // STANDARD
        _SelectionCard(title: "Standard (Hell)", subtitle: "Klassisch & Klar", icon: Icons.wb_sunny_outlined, isSelected: _colorType == ColorBlindnessType.none, onTap: () => _updateTheme(ColorBlindnessType.none), colors: colors),
        const SizedBox(height: 12),

        // DARK MODE
        _SelectionCard(title: "Dunkelmodus", subtitle: "Schont die Augen", icon: Icons.dark_mode_outlined, isSelected: _colorType == ColorBlindnessType.dark, onTap: () => _updateTheme(ColorBlindnessType.dark), colors: colors),
        const SizedBox(height: 12),

        // PINK
        _SelectionCard(title: "Pink / Rose", subtitle: "Sanft & Freundlich", icon: Icons.favorite_border, isSelected: _colorType == ColorBlindnessType.pink, onTap: () => _updateTheme(ColorBlindnessType.pink), colors: colors),
        const SizedBox(height: 12),

        // MIDNIGHT
        _SelectionCard(title: "Mitternacht", subtitle: "Tiefes Blau", icon: Icons.nights_stay_outlined, isSelected: _colorType == ColorBlindnessType.midnight, onTap: () => _updateTheme(ColorBlindnessType.midnight), colors: colors),

        _SelectionCard(
            title: "Wald & Natur",
            subtitle: "Frisch & Grün",
            icon: Icons.forest_outlined, // Passendes Icon
            isSelected: _colorType == ColorBlindnessType.forest,
            onTap: () => _updateTheme(ColorBlindnessType.forest),
            colors: colors
        ),

        const SizedBox(height: 24),
        Text("Barrierefreiheit", style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary)),
        const SizedBox(height: 12),

        _SelectionCard(title: "Rot-Grün", subtitle: "Optimierter Kontrast", icon: Icons.remove_red_eye, isSelected: _colorType == ColorBlindnessType.redGreen, onTap: () => _updateTheme(ColorBlindnessType.redGreen), colors: colors),
        const SizedBox(height: 12),
        _SelectionCard(title: "Blau-Gelb", subtitle: "Angepasste Palette", icon: Icons.palette, isSelected: _colorType == ColorBlindnessType.blueYellow, onTap: () => _updateTheme(ColorBlindnessType.blueYellow), colors: colors),
        const SizedBox(height: 12),

        // FIX 2: MONOCHROM HINZUGEFÜGT
        _SelectionCard(title: "Monochrom", subtitle: "Graustufen", icon: Icons.filter_b_and_w, isSelected: _colorType == ColorBlindnessType.achromatopsia, onTap: () => _updateTheme(ColorBlindnessType.achromatopsia), colors: colors),

        const SizedBox(height: 20),
      ],
    );
  }

  void _updateTheme(ColorBlindnessType type) {
    setState(() => _colorType = type);
    ThemeService().setType(type); // Live Vorschau!
  }

  Widget _buildPage3Name(AppPalette colors) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        Text("Wie dürfen wir\ndich nennen?", textAlign: TextAlign.center, style: _getHeaderStyle(colors)),
        const SizedBox(height: 40),
        TextField(
          onChanged: (val) => setState(() => _name = val),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: colors.primary),
          decoration: InputDecoration(
            filled: true, fillColor: colors.surface,
            hintText: "Dein Vorname", hintStyle: TextStyle(color: colors.textSecondary.withOpacity(0.5)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildPage4BodyStats(AppPalette colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Über dich", style: _getHeaderStyle(colors)),
        const SizedBox(height: 12),
        Text("Wichtig für deine Gesundheitswerte.", style: TextStyle(color: colors.textSecondary, fontSize: 16)),
        const SizedBox(height: 32),

        Text("Geschlecht", style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _BigOptionButton(label: "Frau", icon: Icons.female, isSelected: _gender == 'female', color: Colors.pinkAccent.shade100, onTap: () => setState(() => _gender = 'female'), colors: colors)),
            const SizedBox(width: 16),
            Expanded(child: _BigOptionButton(label: "Mann", icon: Icons.male, isSelected: _gender == 'male', color: Colors.blueAccent.shade100, onTap: () => setState(() => _gender = 'male'), colors: colors)),
          ],
        ),
        const SizedBox(height: 24),

        _buildNumberInput("Alter", "30", "Jahre", (val) => _age = val, colors),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildNumberInput("Größe", "175", "cm", (val) => _height = val, colors)),
            const SizedBox(width: 16),
            Expanded(child: _buildNumberInput("Gewicht", "70", "kg", (val) => _weight = val, colors)),
          ],
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildNumberInput(String label, String hint, String suffix, Function(String) onChanged, AppPalette colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: colors.textPrimary)),
        const SizedBox(height: 8),
        TextField(
          onChanged: (val) => setState(() => onChanged(val)),
          keyboardType: TextInputType.number,
          style: TextStyle(color: colors.textPrimary),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            filled: true, fillColor: colors.surface,
            hintText: hint, hintStyle: TextStyle(color: colors.textSecondary.withOpacity(0.5)),
            suffixText: suffix, suffixStyle: TextStyle(color: colors.textSecondary),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _buildPage5AsthmaType(AppPalette colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Welcher Typ\nbist du?", style: _getHeaderStyle(colors)),
        const SizedBox(height: 32),
        _SelectionCard(title: "Allergisches Asthma", subtitle: "Reaktion auf Pollen, Tierhaare", icon: Icons.nature_people_outlined, isSelected: _asthmaType == 'allergisch', onTap: () => setState(() => _asthmaType = 'allergisch'), colors: colors),
        const SizedBox(height: 16),
        _SelectionCard(title: "Asthma Bronchiale", subtitle: "Nicht-allergische Auslöser", icon: Icons.medical_services_outlined, isSelected: _asthmaType == 'bronchial', onTap: () => setState(() => _asthmaType = 'bronchial'), colors: colors),
        const SizedBox(height: 16),
        _SelectionCard(title: "Unsicher / Gemischt", subtitle: "Kombination oder unbekannt", icon: Icons.help_outline_rounded, isSelected: _asthmaType == 'gemischt', onTap: () => setState(() => _asthmaType = 'gemischt'), colors: colors),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildPage6Lifestyle(AppPalette colors) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        Text("Eine letzte\nFrage.", textAlign: TextAlign.center, style: _getHeaderStyle(colors)),
        const SizedBox(height: 24),
        Text("Rauchst du aktiv?", style: TextStyle(fontSize: 20, color: colors.textPrimary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 40),
        Row(
          children: [
            Expanded(child: _BigOptionButton(label: "Nein", icon: Icons.sentiment_satisfied_alt_rounded, isSelected: _isSmoker == false, color: colors.statusGood, onTap: () => setState(() => _isSmoker = false), colors: colors)),
            const SizedBox(width: 20),
            Expanded(child: _BigOptionButton(label: "Ja", icon: Icons.smoking_rooms_rounded, isSelected: _isSmoker == true, color: colors.primary, onTap: () => setState(() => _isSmoker = true), colors: colors)),
          ],
        ),
        const Spacer(),
      ],
    );
  }

  TextStyle _getHeaderStyle(AppPalette colors) => TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: -1.0, color: colors.textPrimary, height: 1.1);
}

// --- HELPER WIDGETS ---

class _SelectionCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final AppPalette colors;
  const _SelectionCard({required this.title, required this.subtitle, required this.icon, required this.isSelected, required this.onTap, required this.colors});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? colors.surface : colors.surface.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? colors.primary : Colors.transparent, width: 2),
          boxShadow: [BoxShadow(color: isSelected ? colors.primary.withOpacity(0.1) : Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: isSelected ? colors.primary.withOpacity(0.1) : colors.background, shape: BoxShape.circle), child: Icon(icon, color: isSelected ? colors.primary : colors.textSecondary, size: 22)),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isSelected ? colors.primary : colors.textPrimary)), const SizedBox(height: 2), Text(subtitle, style: TextStyle(fontSize: 12, color: colors.textSecondary))])),
            if (isSelected) Icon(Icons.check_circle, color: colors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _BigOptionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;
  final double height;
  final AppPalette colors;

  const _BigOptionButton({required this.label, required this.icon, required this.isSelected, required this.color, required this.onTap, required this.colors, this.height = 120});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: height,
            decoration: BoxDecoration(
                color: isSelected ? color : colors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: isSelected ? color.withOpacity(0.4) : Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))]
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 36, color: isSelected ? Colors.white : colors.textSecondary), const SizedBox(height: 10), Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : colors.textPrimary))])
        )
    );
  }
}