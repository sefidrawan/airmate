import 'package:flutter/material.dart';
import '../widgets/airmate_mascot.dart';
import '../../data/services/theme_service.dart';
// import '../theme/app_palette.dart'; // Nicht zwingend nötig, da ThemeService.colors schon den Typ liefert, aber schadet nicht.

class KnowledgeScreen extends StatelessWidget {
  const KnowledgeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Hier laden wir das aktuelle Theme
    final colors = ThemeService().colors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Wissen & Training', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 22)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Begrüßung
          AvatarSpeechBubble(
            text: "Wissen ist die beste Medizin! Hier findest du Übungen und wichtige Fakten zu deiner Gesundheit.",
            isIntro: true,
          ),
          const SizedBox(height: 30),

          // -------------------------------------------------
          // 1. ATEMTRAINING
          // -------------------------------------------------
          Text("Praktische Übungen", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colors.textSecondary)),
          const SizedBox(height: 16),

          SizedBox(
            height: 170, // Feste Höhe für horizontales Scrollen
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildExerciseCard(context, "Notfall", "Kutschersitz", Icons.airline_seat_recline_normal, colors.statusWarning, _GuideContent.kutschersitzSteps),
                const SizedBox(width: 16),
                _buildExerciseCard(context, "Technik", "Lippenbremse", Icons.filter_list, colors.primary, _GuideContent.lippenbremseSteps),
                const SizedBox(width: 16),
                _buildExerciseCard(context, "Basis", "Nase im Fokus", Icons.face, colors.secondary, _GuideContent.naseSteps),
                const SizedBox(width: 16),
                _buildExerciseCard(context, "Lösen", "Zärtlich husten", Icons.masks, colors.statusGood, _GuideContent.hustenSteps),
                const SizedBox(width: 16),
                _buildExerciseCard(context, "Entspannung", "Gähnen", Icons.sentiment_very_satisfied, colors.primary, _GuideContent.gaehnenSteps),
                const SizedBox(width: 16),
                _buildExerciseCard(context, "Mobilisation", "Vokale", Icons.record_voice_over, colors.secondary, _GuideContent.vokaleSteps),
                const SizedBox(width: 16),
                _buildExerciseCard(context, "Notfall", "Hyperventilation", Icons.bolt, colors.statusDanger, _GuideContent.hyperventilationSteps),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // -------------------------------------------------
          // 2. HINTERGRUNDWISSEN
          // -------------------------------------------------
          Text("Gut zu wissen", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colors.textSecondary)),
          const SizedBox(height: 16),

          // Definition
          _buildInfoTile(
              context,
              "Was ist Asthma eigentlich?",
              "Eine chronische Entzündung...",
              Icons.info_outline,
              colors.secondary,
              _GuideContent.asthmaDefinitionSteps
          ),

          // Zahlen & Fakten (WHO/RKI)
          _buildInfoTile(
              context,
              "Du bist nicht allein",
              "Zahlen & Fakten (WHO/RKI)",
              Icons.public,
              colors.primary,
              _GuideContent.statsSteps
          ),

          // Adhärenz (Warum Medikamente nehmen?)
          _buildInfoTile(
              context,
              "Warum die App nutzen?",
              "Das sagen Studien zur Adhärenz",
              Icons.science,
              colors.statusGood,
              _GuideContent.studySteps
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // --- WIDGETS ---

  // Karte für Übungen (Horizontal)
  Widget _buildExerciseCard(BuildContext context, String category, String title, IconData icon, Color color, List<GuideStepData> steps) {
    final colors = ThemeService().colors;
    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => _showInteractiveGuide(context, title, steps),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 28),
                ),
                const Spacer(),
                Text(category.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: colors.textSecondary)),
                const SizedBox(height: 4),
                Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: colors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Kachel für Infos (Vertikal)
  Widget _buildInfoTile(BuildContext context, String title, String subtitle, IconData icon, Color color, List<GuideStepData> steps) {
    final colors = ThemeService().colors;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        onTap: () => _showInteractiveGuide(context, title, steps),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colors.textPrimary)),
        subtitle: Text(subtitle, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: colors.textSecondary),
      ),
    );
  }

  void _showInteractiveGuide(BuildContext context, String title, List<GuideStepData> steps) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => InteractiveGuideModal(title: title, steps: steps),
    );
  }
}

// ==========================================
// WIDGET: SPRECHBLASE MIT ROBOTER
// ==========================================
class AvatarSpeechBubble extends StatelessWidget {
  final String text;
  final bool isIntro;

  const AvatarSpeechBubble({super.key, required this.text, this.isIntro = false});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeService().colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AirmateMascot(size: 55),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isIntro ? colors.primary.withOpacity(0.1) : colors.surface,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(2, 2))],
              border: Border.all(color: isIntro ? colors.primary.withOpacity(0.2) : Colors.transparent),
            ),
            child: Text(text, style: TextStyle(fontSize: 15, color: colors.textPrimary, height: 1.4)),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// WIDGET: INTERAKTIVER GUIDE (POPUP)
// ==========================================
class InteractiveGuideModal extends StatefulWidget {
  final String title;
  final List<GuideStepData> steps;

  const InteractiveGuideModal({super.key, required this.title, required this.steps});

  @override
  State<InteractiveGuideModal> createState() => _InteractiveGuideModalState();
}

class _InteractiveGuideModalState extends State<InteractiveGuideModal> {
  int _currentStepIndex = 0;

  void _nextStep() {
    if (_currentStepIndex < widget.steps.length - 1) {
      setState(() => _currentStepIndex++);
    } else {
      Navigator.pop(context);
    }
  }

  void _previousStep() {
    if (_currentStepIndex > 0) {
      setState(() => _currentStepIndex--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeService().colors;
    final currentStepData = widget.steps[_currentStepIndex];
    final isLastStep = _currentStepIndex == widget.steps.length - 1;
    final progress = (_currentStepIndex + 1) / widget.steps.length;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                Text(widget.title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colors.textPrimary)),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: colors.background,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  AvatarSpeechBubble(text: currentStepData.avatarText),
                  const SizedBox(height: 40),
                  if (currentStepData.visualIcon != null)
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                          color: colors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.primary.withOpacity(0.3), width: 2)
                      ),
                      child: Icon(currentStepData.visualIcon, size: 80, color: colors.primary),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentStepIndex > 0)
                  TextButton(onPressed: _previousStep, child: Text("Zurück", style: TextStyle(color: colors.textSecondary)))
                else
                  const SizedBox(width: 60),

                ElevatedButton(
                  onPressed: _nextStep,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: isLastStep ? colors.statusGood : colors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))
                  ),
                  child: Text(isLastStep ? "Fertig" : "Weiter"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// DATEN & INHALT
// ==========================================

class GuideStepData {
  final String avatarText;
  final IconData? visualIcon;
  const GuideStepData({required this.avatarText, this.visualIcon});
}

class _GuideContent {

  // --- ÜBUNGEN (Bestand) ---
  static const List<GuideStepData> kutschersitzSteps = [
    GuideStepData(avatarText: "Der Kutschersitz entlastet deine Atemhilfsmuskulatur sofort. Nutze ihn bei Atemnot oder nach dem Sport.", visualIcon: Icons.info_outline),
    GuideStepData(avatarText: "Setze dich auf die vordere Kante eines Stuhls. Die Beine stehen fest auf dem Boden, etwas breiter als die Hüfte.", visualIcon: Icons.chair_alt),
    GuideStepData(avatarText: "Stütze nun deine Unterarme auf den Oberschenkeln ab. Die Hände hängen ganz locker dazwischen.", visualIcon: Icons.airline_seat_recline_normal),
    GuideStepData(avatarText: "Mach den Rücken leicht rund und lass den Kopf entspannt hängen. Atme ruhig tief in den Rücken ein.", visualIcon: Icons.self_improvement),
  ];

  static const List<GuideStepData> lippenbremseSteps = [
    GuideStepData(avatarText: "Die Lippenbremse verhindert, dass deine Atemwege beim Ausatmen zusammenfallen. Das ist Technik Nr. 1!", visualIcon: Icons.priority_high),
    GuideStepData(avatarText: "Atme entspannt durch die Nase ein. Zähle innerlich bis 2.", visualIcon: Icons.timer_3),
    GuideStepData(avatarText: "Lege die Lippen locker aufeinander, als ob du pfeifen oder eine Kerze auspusten willst.", visualIcon: Icons.face),
    GuideStepData(avatarText: "Atme nun sehr langsam gegen diesen Widerstand aus. Die Luft sollte 'abgebremst' entweichen. Nicht pressen!", visualIcon: Icons.air),
  ];

  static const List<GuideStepData> naseSteps = [
    GuideStepData(avatarText: "Die Nase ist dein natürlicher Luftfilter. Sie wärmt, befeuchtet und reinigt die Luft.", visualIcon: Icons.filter_alt_outlined),
    GuideStepData(avatarText: "Versuche im Alltag bewusst darauf zu achten: Mund zu, Atmung durch die Nase.", visualIcon: Icons.face_retouching_natural),
    GuideStepData(avatarText: "Bei verstopfter Nase: Nutze eine Nasendusche oder Inhalation, um sie frei zu halten.", visualIcon: Icons.water_drop),
  ];

  static const List<GuideStepData> hustenSteps = [
    GuideStepData(avatarText: "Starkes Husten reizt die Bronchien. Wir lernen das 'Huffing' (Anhauchen).", visualIcon: Icons.shield),
    GuideStepData(avatarText: "Atme tief ein. Statt zu husten, hauche kräftig aus, als würdest du eine Scheibe anhauchen ('HAAAACH').", visualIcon: Icons.air),
    GuideStepData(avatarText: "Wiederhole das 2-3 Mal. Das befördert den Schleim schonend nach oben, ohne die Bronchien zu reizen.", visualIcon: Icons.clean_hands),
  ];

  static const List<GuideStepData> gaehnenSteps = [
    GuideStepData(avatarText: "Gähnen löst Spannung und weitet den Rachen.", visualIcon: Icons.lightbulb_outline),
    GuideStepData(avatarText: "Öffne den Mund weit und versuche bewusst, ein herzhaftes Gähnen zu provozieren.", visualIcon: Icons.sentiment_very_satisfied),
    GuideStepData(avatarText: "Spürst du, wie sich der Brustkorb weitet? Das entspannt Zwerchfell und Stimmlippen.", visualIcon: Icons.accessibility_new),
  ];

  static const List<GuideStepData> vokaleSteps = [
    GuideStepData(avatarText: "Töne erzeugen Vibrationen im Brustkorb. Das hilft, festsitzenden Schleim zu lösen.", visualIcon: Icons.music_note),
    GuideStepData(avatarText: "Atme tief ein. Beim Ausatmen summe ein langes 'Mmmmmm' oder 'Oooooo'.", visualIcon: Icons.mic),
    GuideStepData(avatarText: "Lege dabei die Hand auf den Brustkorb. Spürst du das Vibrieren?", visualIcon: Icons.vibration),
  ];

  static const List<GuideStepData> hyperventilationSteps = [
    GuideStepData(avatarText: "Wenn du zu schnell atmest, kribbeln oft Hände und Lippen. Keine Panik!", visualIcon: Icons.warning_amber_rounded),
    GuideStepData(avatarText: "Nutze die Lippenbremse, um das Ausatmen zu verlängern.", visualIcon: Icons.timelapse),
    GuideStepData(avatarText: "Hilft das nicht: Forme deine Hände zu einer Schale vor Mund und Nase und atme dort hinein.", visualIcon: Icons.pan_tool),
  ];

  // --- HINTERGRUNDWISSEN (Neu) ---

  // THEMA 1: Definition
  static const List<GuideStepData> asthmaDefinitionSteps = [
    GuideStepData(avatarText: "Vielleicht fragst du dich: Was passiert da eigentlich in meiner Lunge?", visualIcon: Icons.question_mark),
    GuideStepData(avatarText: "Asthma bronchiale ist eine chronische Entzündung der Atemwege. Sie kann in jedem Alter auftreten.", visualIcon: Icons.medical_services),
    GuideStepData(avatarText: "Deine Bronchien verengen sich manchmal. Das führt zu pfeifender Atmung, Kurzatmigkeit oder Luftnot.", visualIcon: Icons.waves),
    GuideStepData(avatarText: "Das Gute ist: Durch Therapie können wir diese Entzündung kontrollieren und Schäden vermeiden.", visualIcon: Icons.check_circle),
  ];

  // THEMA 2: Statistiken (WHO/RKI)
  static const List<GuideStepData> statsSteps = [
    GuideStepData(avatarText: "Du bist nicht allein! Weltweit leiden über 300 Millionen Menschen an Asthma.", visualIcon: Icons.public),
    GuideStepData(avatarText: "In Deutschland sind etwa 6,2% der Erwachsenen betroffen. Frauen sogar etwas häufiger als Männer.", visualIcon: Icons.people),
    GuideStepData(avatarText: "Viele von ihnen führen ein völlig normales Leben – dank guter Kontrolle und Wissen.", visualIcon: Icons.sentiment_very_satisfied),
  ];

  // THEMA 3: Studien / Warum App?
  static const List<GuideStepData> studySteps = [
    GuideStepData(avatarText: "Viele Patienten vergessen ihre Medikamente oder nehmen sie unregelmäßig. Das nennt man 'mangelnde Adhärenz'.", visualIcon: Icons.warning_amber),
    GuideStepData(avatarText: "Das ist gefährlich: Es führt zu mehr Notaufnahmen und Krankenhausaufenthalten.", visualIcon: Icons.local_hospital),
    GuideStepData(avatarText: "Die gute Nachricht: Studien zeigen, dass Apps wie diese hier helfen!", visualIcon: Icons.smartphone),
    GuideStepData(avatarText: "Über 50% der Nutzer verbessern durch eine App ihre Medikamenteneinnahme. Gamification und Tracking helfen dir dabei.", visualIcon: Icons.videogame_asset),
  ];
}