import 'package:flutter/material.dart';
import '../../app_config.dart';

// Import google_mobile_ads nur, wenn wir es wirklich nutzen wollen.
// Um Fehler zu vermeiden, machen wir hier einen "Dummy", der nichts tut.

class AdBannerWidget extends StatelessWidget {
  const AdBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Da wir keine Ads haben, geben wir einfach ein leeres Widget zurück.
    // So gibt es keine Import-Fehler und keine roten Balken.
    return const SizedBox.shrink();
  }
}