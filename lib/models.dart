import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// One illustrated word with a missing part (letter or syllable).
class Mot {
  final String mot;
  final String image;
  final String syllabeManquante;
  final List<String> distracteurs;

  const Mot({
    required this.mot,
    required this.image,
    required this.syllabeManquante,
    required this.distracteurs,
  });

  factory Mot.fromJson(Map<String, dynamic> j) => Mot(
        mot: j['mot'] as String,
        image: j['image'] as String,
        syllabeManquante: j['syllabe_manquante'] as String,
        distracteurs: List<String>.from(j['distracteurs'] as List),
      );

  /// The first occurrence of the missing part is the one hidden.
  int get _start {
    final i = mot.indexOf(syllabeManquante);
    return i < 0 ? 0 : i;
  }

  String get avant => mot.substring(0, _start);
  String get apres => mot.substring(_start + syllabeManquante.length);

  /// Correct answer + distractors (3 to 4 labels in total).
  List<String> get options => [syllabeManquante, ...distracteurs.take(3)];
}

class Chapitre {
  final int id;
  final String titre;
  final String icone;
  final List<Mot> mots;

  const Chapitre({
    required this.id,
    required this.titre,
    required this.icone,
    required this.mots,
  });

  factory Chapitre.fromJson(Map<String, dynamic> j) => Chapitre(
        id: j['id'] as int,
        titre: j['titre'] as String,
        icone: j['icone'] as String,
        mots: (j['mots'] as List)
            .map((m) => Mot.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}

/// Loads the local JSON file bundled with the app.
Future<List<Chapitre>> chargerChapitres() async {
  final raw = await rootBundle.loadString('assets/data/chapitres.json');
  final data = jsonDecode(raw) as Map<String, dynamic>;
  return (data['chapitres'] as List)
      .map((c) => Chapitre.fromJson(c as Map<String, dynamic>))
      .toList();
}
