Hier ist ein professionelles **README.md** für dein Git-Repository. Es fasst alle Funktionen, die wir entwickelt haben, sowie den wissenschaftlichen Hintergrund aus deiner Dokumentation zusammen.

Du kannst diesen Text einfach kopieren und in die Datei `README.md` in deinem Projektordner einfügen.

-----

# 🌬️ Airmate - Dein digitaler Asthma-Begleiter



**Airmate** ist eine mobile E-Health-Anwendung zur Unterstützung des Selbstmanagements für Patienten mit Asthma Bronchiale oder allergischem Asthma. Die App wurde im Rahmen des Moduls "Digital Health" an der HAW Hamburg entwickelt.

-----

## 📖 Über das Projekt

Asthma bronchiale betrifft weltweit über 300 Millionen Menschen. Ein Hauptproblem in der Behandlung ist die mangelnde Adhärenz (Therapietreue) und Unsicherheit im Umgang mit Notfällen.

**Airmate** adressiert diese Probleme durch einen **multimodalen Ansatz**:

1.  **Monitoring:** Erfassung von Symptomen, Medikamenten und Peak-Flow-Werten.
2.  **Prävention:** Echtzeit-Analyse von Umweltfaktoren (Pollen, Wetter, Luftqualität).
3.  **Edukation:** Interaktive Lernmodule mit einem virtuellen Assistenten.
4.  **Sicherheit:** Ein schnell zugänglicher Notfallmodus.

> **Datenschutz (Local-First):** Sensible Gesundheitsdaten werden ausschließlich lokal auf dem Endgerät gespeichert (`shared_preferences`). Es erfolgt kein Upload von Patientendaten in eine Cloud.

-----

## ✨ Hauptfunktionen

### 🏠 Smart Dashboard

* **Echtzeit-Umweltanalyse:** Zeigt Temperatur, Luftfeuchtigkeit, Feinstaub und spezifische Pollenbelastung (Birke, Gräser, Erle, Ambrosia) basierend auf dem GPS-Standort.
* **Intelligente Ampel:** Eine Logik bewertet die Wetterdaten und warnt proaktiv vor Risiken (z. B. "Hohe Pollenbelastung" oder "Extreme Kälte").
* **Daily Tips:** Täglich wechselnde, medizinisch fundierte Ratschläge vom Airmate-Mascot.

### 📝 Interaktives Tagebuch

* **Tracking:** Erfassung von Symptomen (Mehrfachauswahl) und Auslösern.
* **Visueller Peak Flow:** Eingabe über einen Slider mit direktem Farb-Feedback (Grün/Gelb/Rot) gemäß medizinischer Standards.
* **ACT™ (Asthma Control Test):** Integrierter, 5-stufiger Selbsttest zur Bewertung der Asthmakontrolle über die letzten 4 Wochen.

### 🎓 Wissens-Center (Edu-Tech)

* **Airmate Mascot:** Ein animierter 2D-Roboter führt durch die Lerninhalte.
* **Interaktive Guides:** Schritt-für-Schritt-Anleitungen für Atemtechniken (z. B. Lippenbremse, Kutschersitz) und Inhalation.
* **Medizinisches Hintergrundwissen:** Informationen zu Medikamenten (Controller vs. Reliever) und Krankheitsbildern.

### 🚨 Notfall-Modus

* **One-Click Notruf:** Großer Button zur Wahl der 112.
* **Ruhe bewahren:** Beruhigende Ansprache des Patienten mit Namen.
* **1-2-3 Plan:** Klare Handlungsanweisungen für den Akutfall (Position einnehmen -\> Spray nutzen -\> Hilfe rufen).

-----

## 🛠️ Technologie-Stack

* **Framework:** [Flutter](https://flutter.dev/) (Dart)
* **Architektur:** Layered Architecture (Presentation, Domain, Data)
* **Wichtige Pakete:**
    * `geolocator`: Für lokale Wetterdaten.
    * `http`: Kommunikation mit APIs.
    * `shared_preferences`: Lokale Datenspeicherung.
    * `intl`: Datumsformatierung.
* **Externe APIs:**
    * [Open-Meteo](https://open-meteo.com/): Wetter-, Luftqualitäts- und Pollendaten (Open Source).
    * [OpenStreetMap (Nominatim)](https://nominatim.org/): Reverse Geocoding (Koordinaten zu Stadtname).

-----

## 🚀 Installation & Setup
flutter build web --release

1.  **Repository klonen:**
    ```bash
    git clone https://git.haw-hamburg.de/infwtv291/airmate.git
    ```
2.  **In den Ordner wechseln:**
    ```bash
    cd airmate
    ```
3.  **Abhängigkeiten laden:**
    ```bash
    flutter pub get
    ```
4.  **App starten:**
    ```bash
    flutter run
    ```

-----

## 📂 Projektstruktur

```
lib/
├── data/
│   ├── models/       # Datenmodelle (DiaryEntry, WeatherData)
│   └── services/     # API-Calls und lokale Datenbank (DiaryService, WeatherService)
├── presentation/
│   ├── screens/      # Die sichtbaren Seiten (Dashboard, Diary, Knowledge, Emergency)
│   └── widgets/      # Wiederverwendbare Bausteine (AirmateMascot, ActModal)
└── main.dart         # Einstiegspunkt
```

-----

## 👥 Das Team (Digital Health WiSe25)

**Konzeption & Wissenschaft (MA):**

* Julia Tewes 
* Brian Lucius 

**Technische Entwicklung (BA):**

* Habib Sefidrawan 
* Bahoz Shekho 

**Dozierende:**

* Sabine Wöhlke 
* Klaus-Peter Kossakowski 

-----

*Dieses Projekt dient ausschließlich zu Lehrzwecken im Rahmen des Digital Health Praktikums.*