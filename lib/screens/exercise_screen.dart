import 'dart:math';

import 'package:flutter/material.dart';

import '../audio.dart';
import '../models.dart';
import '../progress.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import 'result_screen.dart';

/// Screen 2: the single exercise type (complete the word).
/// Runs the chapter practice, then the end-of-chapter mini test.
class ExerciseScreen extends StatefulWidget {
  final Chapitre chapitre;
  final List<Chapitre> chapitres;
  final Progression progression;
  final Voix voix;
  final bool modeTest;

  const ExerciseScreen({
    super.key,
    required this.chapitre,
    required this.chapitres,
    required this.progression,
    required this.voix,
    this.modeTest = false,
  });

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen>
    with SingleTickerProviderStateMixin {
  final _rnd = Random();
  late bool _test = widget.modeTest;
  late List<Mot> _mots;
  late List<String> _options;
  int _index = 0;
  bool _resolu = false;
  bool _erreurSurCeMot = false;
  int _reussisDuPremierCoup = 0;
  int? _etiquetteQuiTremble;

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  Mot get _mot => _mots[_index];
  Color get _couleur =>
      couleursChapitres[(widget.chapitre.id - 1) % couleursChapitres.length];

  @override
  void initState() {
    super.initState();
    _demarrer();
  }

  @override
  void dispose() {
    _shake.dispose();
    widget.voix.stop();
    super.dispose();
  }

  void _demarrer() {
    _mots = List.of(widget.chapitre.mots);
    if (_test) _mots.shuffle(_rnd); // test reuses the chapter, new order
    _index = 0;
    _reussisDuPremierCoup = 0;
    _preparerMot();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_test) await widget.voix.dire('Petit jeu !');
      _ecouter();
    });
  }

  void _preparerMot() {
    _options = List.of(_mot.options)..shuffle(_rnd);
    _resolu = false;
    _erreurSurCeMot = false;
    _etiquetteQuiTremble = null;
  }

  void _ecouter() => widget.voix.dire(_mot.mot);

  Future<void> _choisir(int i) async {
    if (_resolu) return;
    if (_options[i] == _mot.syllabeManquante) {
      setState(() => _resolu = true);
      if (!_erreurSurCeMot) _reussisDuPremierCoup++;
      await widget.voix.sonPositif();
      await widget.voix.bravo();
      await widget.voix.dire(_mot.mot);
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) _suivant();
    } else {
      // No penalty: the label shakes, the child tries again.
      _erreurSurCeMot = true;
      setState(() => _etiquetteQuiTremble = i);
      _shake.forward(from: 0);
      widget.voix.dire('Essaie encore !');
    }
  }

  void _suivant() {
    if (_index < _mots.length - 1) {
      setState(() {
        _index++;
        _preparerMot();
      });
      _ecouter();
      return;
    }
    if (!_test) {
      // Practice finished: start the mini test on the same screen.
      setState(() {
        _test = true;
        _demarrer();
      });
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ResultScreen(
        chapitre: widget.chapitre,
        chapitres: widget.chapitres,
        progression: widget.progression,
        voix: widget.voix,
        score: _reussisDuPremierCoup,
        total: _mots.length,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _couleur.withValues(alpha: 0.12),
      body: SafeArea(
        child: Column(
          children: [
            _barreHaut(),
            const SizedBox(height: 8),
            Mascotte(taille: 56, joyeux: _resolu),
            Expanded(child: _carteMot()),
            _etiquettes(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _barreHaut() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          _BoutonRond(
            icone: Icons.home_rounded,
            couleur: Colors.white,
            couleurIcone: _couleur,
            onTap: () => Navigator.of(context).pop(),
          ),
          Expanded(
            // Progress dots (no timer, no score shown during play).
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              children: [
                for (var i = 0; i < _mots.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: i == _index ? 22 : 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: i < _index || (i == _index && _resolu)
                          ? _couleur
                          : Colors.white,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: _couleur, width: 2),
                    ),
                  ),
              ],
            ),
          ),
          if (_test)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Text('⭐', style: TextStyle(fontSize: 36)),
            )
          else
            const SizedBox(width: 64),
        ],
      ),
    );
  }

  Widget _carteMot() {
    final style = TextStyle(
      fontSize: 64,
      fontWeight: FontWeight.bold,
      color: Colors.grey.shade800,
    );
    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Container(
          key: ValueKey('${_test}_$_index'),
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(36),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_mot.image, style: const TextStyle(fontSize: 110)),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_mot.avant, style: style),
                    _caseManquante(style),
                    Text(_mot.apres, style: style),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _BoutonRond(
                icone: Icons.volume_up_rounded,
                couleur: _couleur,
                couleurIcone: Colors.white,
                onTap: _ecouter,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _caseManquante(TextStyle style) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      constraints: const BoxConstraints(minWidth: 60),
      decoration: BoxDecoration(
        color: _resolu ? Colors.transparent : const Color(0xFFFFF1B8),
        borderRadius: BorderRadius.circular(14),
        border: Border(
          bottom: BorderSide(color: _couleur, width: _resolu ? 0 : 5),
        ),
      ),
      child: _resolu
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              builder: (_, s, child) => Transform.scale(scale: s, child: child),
              child: Text(_mot.syllabeManquante,
                  style: style.copyWith(color: _couleur)),
            )
          : Text(' ', style: style),
    );
  }

  Widget _etiquettes() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 16,
      children: [
        for (var i = 0; i < _options.length; i++)
          AnimatedBuilder(
            animation: _shake,
            builder: (context, child) {
              final dx = _etiquetteQuiTremble == i
                  ? sin(_shake.value * pi * 6) * 12 * (1 - _shake.value)
                  : 0.0;
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: Material(
              color: _couleur,
              elevation: 4,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => _choisir(i),
                child: Container(
                  constraints:
                      const BoxConstraints(minWidth: 120, minHeight: 88),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _options[i],
                    style: const TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BoutonRond extends StatelessWidget {
  final IconData icone;
  final Color couleur;
  final Color couleurIcone;
  final VoidCallback onTap;

  const _BoutonRond({
    required this.icone,
    required this.couleur,
    required this.couleurIcone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: couleur,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 72,
          height: 72,
          child: Icon(icone, size: 42, color: couleurIcone),
        ),
      ),
    );
  }
}
