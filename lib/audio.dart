import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// French text-to-speech (device engine, offline) + a local chime.
class Voix {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  final _rnd = Random();

  static const _bravos = ['Bravo !', 'Super !', 'Génial !', 'Très bien !'];

  Future<void> init() async {
    await _tts.setLanguage('fr-FR');
    await _tts.setSpeechRate(0.42); // slow and clear for young children
    await _tts.setPitch(1.1);
    await _tts.awaitSpeakCompletion(true);
  }

  Future<void> dire(String texte) async {
    await _tts.stop();
    await _tts.speak(texte);
  }

  Future<void> bravo() => dire(_bravos[_rnd.nextInt(_bravos.length)]);

  Future<void> sonPositif() async {
    await _player.stop();
    await _player.play(AssetSource('sounds/bravo.wav'));
  }

  Future<void> stop() => _tts.stop();
}
