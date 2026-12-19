# Je lis ! — MVP Flutter (méthode syllabique, 4-6 ans)

100 % hors ligne, sans compte, sans backend, sans publicité, sans collecte de données.

## Lancer (Flutter >= 3.22)
```bash
cd lire_syllabes
flutter pub get
flutter run
```
La synthèse vocale utilise le moteur du téléphone : vérifier que la voix française
(fr-FR) est installée hors ligne (Android : Paramètres > Synthèse vocale).

## Fichiers
- `lib/main.dart` : démarrage, chargement JSON + progression, thème
- `lib/screens/home_screen.dart` : écran 1, chapitres + espace parent (calcul)
- `lib/screens/exercise_screen.dart` : écran 2, exercice puis mini-test
- `lib/screens/result_screen.dart` : écran 3, étoiles et déblocage
- `lib/models.dart`, `lib/progress.dart`, `lib/audio.dart`, `lib/theme.dart`, `lib/widgets/mascot.dart`
- `assets/data/chapitres.json` : 4 chapitres x 8 mots
- `assets/fonts/` : Andika (SIL, licence OFL), `assets/sounds/bravo.wav` : carillon généré

Étoiles du test : 7-8 bonnes du premier coup = 3, 5-6 = 2, sinon 1. Déblocage à partir de 2 étoiles.
