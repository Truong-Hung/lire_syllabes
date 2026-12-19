import 'package:shared_preferences/shared_preferences.dart';

/// Local progress only (device storage, no personal data).
class Progression {
  static const _kDebloque = 'chapitre_debloque';
  final SharedPreferences _prefs;

  Progression._(this._prefs);

  static Future<Progression> charger() async =>
      Progression._(await SharedPreferences.getInstance());

  /// Highest unlocked chapter id (chapter 1 is always open).
  int get dernierDebloque => _prefs.getInt(_kDebloque) ?? 1;

  bool estDebloque(int chapitreId) => chapitreId <= dernierDebloque;

  int etoiles(int chapitreId) => _prefs.getInt('etoiles_$chapitreId') ?? 0;

  /// Saves the best star count and unlocks the next chapter if passed.
  Future<void> enregistrerTest(int chapitreId, int etoiles,
      {required bool reussi}) async {
    if (etoiles > this.etoiles(chapitreId)) {
      await _prefs.setInt('etoiles_$chapitreId', etoiles);
    }
    if (reussi && chapitreId + 1 > dernierDebloque) {
      await _prefs.setInt(_kDebloque, chapitreId + 1);
    }
  }
}
