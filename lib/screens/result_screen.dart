import 'package:flutter/material.dart';

import '../audio.dart';
import '../models.dart';
import '../progress.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import 'exercise_screen.dart';

/// Screen 3: mini test result, shown as 1 to 3 stars (never zero).
class ResultScreen extends StatefulWidget {
  final Chapitre chapitre;
  final List<Chapitre> chapitres;
  final Progression progression;
  final Voix voix;
  final int score; // words found on the first try
  final int total;

  const ResultScreen({
    super.key,
    required this.chapitre,
    required this.chapitres,
    required this.progression,
    required this.voix,
    required this.score,
    required this.total,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final int _etoiles = _calculerEtoiles();

  /// Test passed (next chapter unlocked) from 2 stars.
  bool get _reussi => _etoiles >= 2;

  int _calculerEtoiles() {
    final ratio = widget.total == 0 ? 1.0 : widget.score / widget.total;
    if (ratio >= 0.85) return 3; // 7 or 8 out of 8
    if (ratio >= 0.6) return 2; // 5 or 6 out of 8
    return 1;
  }

  @override
  void initState() {
    super.initState();
    widget.progression
        .enregistrerTest(widget.chapitre.id, _etoiles, reussi: _reussi);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.voix.dire(switch (_etoiles) {
        3 => 'Bravo, champion !',
        2 => 'Très bien ! Tu as gagné !',
        _ => 'Bien joué ! On rejoue ensemble ?',
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final couleur =
        couleursChapitres[(widget.chapitre.id - 1) % couleursChapitres.length];
    final dernier = widget.chapitre.id == widget.chapitres.last.id;

    return Scaffold(
      backgroundColor: couleur.withValues(alpha: 0.15),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Mascotte(taille: 110, joyeux: true),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 500 + 300 * i),
                      curve: Curves.elasticOut,
                      builder: (_, s, child) =>
                          Transform.scale(scale: s, child: child),
                      child: Icon(
                        i < _etoiles ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 96,
                        color: i < _etoiles
                            ? const Color(0xFFFFC107)
                            : Colors.black26,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (_reussi && !dernier)
                const Text('🔓', style: TextStyle(fontSize: 64)),
              if (_reussi && dernier)
                const Text('🏆', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _GrosBouton(
                    icone: Icons.home_rounded,
                    couleur: couleur,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 32),
                  _GrosBouton(
                    icone: Icons.replay_rounded,
                    couleur: Colors.white,
                    couleurIcone: couleur,
                    onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => ExerciseScreen(
                          chapitre: widget.chapitre,
                          chapitres: widget.chapitres,
                          progression: widget.progression,
                          voix: widget.voix,
                          modeTest: true,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrosBouton extends StatelessWidget {
  final IconData icone;
  final Color couleur;
  final Color couleurIcone;
  final VoidCallback onTap;

  const _GrosBouton({
    required this.icone,
    required this.couleur,
    this.couleurIcone = Colors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: couleur,
      shape: const CircleBorder(),
      elevation: 5,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 104,
          height: 104,
          child: Icon(icone, size: 60, color: couleurIcone),
        ),
      ),
    );
  }
}
