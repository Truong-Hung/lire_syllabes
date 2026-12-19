import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'audio.dart';
import 'models.dart';
import 'progress.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final chapitres = await chargerChapitres();
  final progression = await Progression.charger();
  final voix = Voix();
  await voix.init();

  runApp(LireApp(chapitres: chapitres, progression: progression, voix: voix));
}

class LireApp extends StatelessWidget {
  final List<Chapitre> chapitres;
  final Progression progression;
  final Voix voix;

  const LireApp({
    super.key,
    required this.chapitres,
    required this.progression,
    required this.voix,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Je lis !',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Andika',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF8A00)),
        scaffoldBackgroundColor: const Color(0xFFFFF6E5),
        useMaterial3: true,
      ),
      home: HomeScreen(
        chapitres: chapitres,
        progression: progression,
        voix: voix,
      ),
    );
  }
}
