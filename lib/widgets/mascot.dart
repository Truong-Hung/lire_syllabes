import 'dart:math';

import 'package:flutter/material.dart';

/// Simple mascot: a gently floating owl that jumps when [joyeux] is true.
class Mascotte extends StatefulWidget {
  final double taille;
  final bool joyeux;

  const Mascotte({super.key, this.taille = 64, this.joyeux = false});

  @override
  State<Mascotte> createState() => _MascotteState();
}

class _MascotteState extends State<Mascotte>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value);
        final dy = widget.joyeux ? -18 * t : -6 * t;
        final angle = widget.joyeux ? 0.15 * sin(t * pi * 2) : 0.0;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(angle: angle, child: child),
        );
      },
      child: Text('🦉', style: TextStyle(fontSize: widget.taille)),
    );
  }
}
