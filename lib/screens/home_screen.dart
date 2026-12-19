import 'dart:math';

import 'package:flutter/material.dart';

import '../audio.dart';
import '../models.dart';
import '../progress.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import 'exercise_screen.dart';

/// Screen 1: big chapter buttons (locked / unlocked) + parent area.
class HomeScreen extends StatefulWidget {
  final List<Chapitre> chapitres;
  final Progression progression;
  final Voix voix;

  const HomeScreen({
    super.key,
    required this.chapitres,
    required this.progression,
    required this.voix,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => widget.voix.dire('Choisis un chapitre !'));
  }

  Future<void> _ouvrir(Chapitre c) async {
    if (!widget.progression.estDebloque(c.id)) {
      widget.voix.dire('Pas encore ! Finis le chapitre d’avant.');
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ExerciseScreen(
        chapitre: c,
        chapitres: widget.chapitres,
        progression: widget.progression,
        voix: widget.voix,
      ),
    ));
    setState(() {}); // refresh locks and stars
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                tooltip: 'Espace parent',
                iconSize: 32,
                color: Colors.black38,
                icon: const Icon(Icons.lock_outline),
                onPressed: () => _espaceParent(context),
              ),
            ),
            const Mascotte(taille: 80),
            const SizedBox(height: 8),
            const Text('Je lis !',
                style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                padding: const EdgeInsets.all(20),
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                children: [
                  for (var i = 0; i < widget.chapitres.length; i++)
                    _BoutonChapitre(
                      chapitre: widget.chapitres[i],
                      couleur: couleursChapitres[i % couleursChapitres.length],
                      debloque: widget.progression
                          .estDebloque(widget.chapitres[i].id),
                      etoiles:
                          widget.progression.etoiles(widget.chapitres[i].id),
                      onTap: () => _ouvrir(widget.chapitres[i]),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Parent gate: a small addition, then an empty parent area.
  Future<void> _espaceParent(BuildContext context) async {
    final rnd = Random();
    final a = 10 + rnd.nextInt(10);
    final b = 5 + rnd.nextInt(10);
    final ctrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Espace parent'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Combien font $a + $b ?',
                style: const TextStyle(fontSize: 22)),
            TextField(
              controller: ctrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 24),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () =>
                  Navigator.pop(ctx, int.tryParse(ctrl.text.trim()) == a + b),
              child: const Text('Valider')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Espace parent'),
        content: const Text('Bientôt disponible.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Fermer')),
        ],
      ),
    );
  }
}

class _BoutonChapitre extends StatelessWidget {
  final Chapitre chapitre;
  final Color couleur;
  final bool debloque;
  final int etoiles;
  final VoidCallback onTap;

  const _BoutonChapitre({
    required this.chapitre,
    required this.couleur,
    required this.debloque,
    required this.etoiles,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: debloque ? couleur : Colors.grey.shade400,
      borderRadius: BorderRadius.circular(32),
      elevation: debloque ? 6 : 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(32),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(debloque ? chapitre.icone : '🔒',
                  style: const TextStyle(fontSize: 52)),
              const SizedBox(height: 4),
              Text('${chapitre.id}',
                  style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    Icon(i < etoiles ? Icons.star : Icons.star_border,
                        color: Colors.white, size: 26),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
