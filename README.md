# Monero Academy

Application Flutter Android éducative et hors ligne : leçons sur Monero, quiz à
déblocage progressif et laboratoire qui simule le minage (SHA-256, 0,6 XMR
virtuel par bloc). Projet d'école. Les XMR sont virtuels et sans valeur réelle.

## Lancer

Guide pas à pas pour Android Studio (en anglais) : [docs/ANDROID_STUDIO.md](docs/ANDROID_STUDIO.md).

```bash
flutter pub get
flutter run                  # émulateur ou téléphone branché
flutter build apk --release  # build/app/outputs/flutter-apk/app-release.apk
```

Testé avec Flutter 3.50 (Dart 3.14). Le Material vient du package
`material_ui` (nouveau standard depuis Flutter 3.47).

## Structure

```text
lib/
├── main.dart                 # ouvre la base, crée les contrôleurs, runApp
├── app.dart                  # thème, RootShell (NavigationBar à 4 onglets)
├── constants.dart            # récompense 0,6, seuil 70 %, difficulté 1 à 6
├── models/                   # Lesson, QuizQuestion, MinedBlock
├── data/app_database.dart    # toutes les requêtes SQLite (sqflite)
├── data/seed_content.dart    # 8 leçons, 32 questions
├── mining/mining_worker.dart # boucle SHA-256 dans un Isolate
├── controllers/              # ProgressController, MiningController (provider)
├── screens/                  # Accueil, Leçons, Détail, Quiz, Résultat, Labo, Historique
└── widgets/                  # LessonTile, StatTile, XmrAmount, ProgressRing, ...
```

## Vérifications à la main

| Fonctionnalité | Vérification |
| --- | --- |
| Recherche de leçons | Taper « hach » affiche « Fonctions de hachage » |
| Quiz et déblocage | 70 % ou plus débloque la leçon suivante ; le dernier quiz débloque le laboratoire |
| Progression | Les scores restent après redémarrage ; « Réinitialiser » remet tout à zéro |
| Minage | Les compteurs bougent sans saccade ; « Arrêter » les fige |
| Récompenses | Chaque bloc ajoute 0,6 XMR ; balayer un bloc retire 0,6 XMR |

Note : aux faibles difficultés, une pause de 0,6 s est imposée entre deux blocs
pour ne pas inonder l'historique. Le hashrate est calculé hors pauses.
