import 'package:shared_preferences/shared_preferences.dart';
import '../models/sudoku_puzzle.dart';

class SettingsRepository {
  final SharedPreferences _prefs;

  SettingsRepository(this._prefs);

  bool getSoundEnabled() => _prefs.getBool('sound') ?? true;
  Future<void> setSoundEnabled(bool value) => _prefs.setBool('sound', value);

  bool getHapticsEnabled() => _prefs.getBool('haptics') ?? true;
  Future<void> setHapticsEnabled(bool value) => _prefs.setBool('haptics', value);

  int getTotalSolved() => _prefs.getInt('totalSolved') ?? 0;
  Future<void> setTotalSolved(int value) => _prefs.setInt('totalSolved', value);

  int getDailyStreak() => _prefs.getInt('dailyStreak') ?? 0;
  Future<void> setDailyStreak(int value) => _prefs.setInt('dailyStreak', value);

  int getThemeIndex() => _prefs.getInt('themeIndex') ?? 0;
  Future<void> setThemeIndex(int value) => _prefs.setInt('themeIndex', value);

  bool getHighContrastEnabled() => _prefs.getBool('highContrast') ?? false;
  Future<void> setHighContrastEnabled(bool value) => _prefs.setBool('highContrast', value);

  bool getLargeFontEnabled() => _prefs.getBool('largeFont') ?? false;
  Future<void> setLargeFontEnabled(bool value) => _prefs.setBool('largeFont', value);

  bool getAnimationsEnabled() => _prefs.getBool('animations') ?? true;
  Future<void> setAnimationsEnabled(bool value) => _prefs.setBool('animations', value);

  int? getBestTime(Difficulty difficulty) => _prefs.getInt('best_${difficulty.name}');
  Future<void> setBestTime(Difficulty difficulty, int value) =>
      _prefs.setInt('best_${difficulty.name}', value);

  List<String> getUnlockedAchievements() =>
      _prefs.getStringList('unlocked_achievements') ?? [];
  Future<void> setUnlockedAchievements(List<String> list) =>
      _prefs.setStringList('unlocked_achievements', list);

  bool getHasWonMini() => _prefs.getBool('hasWonMini') ?? false;
  Future<void> setHasWonMini(bool value) => _prefs.setBool('hasWonMini', value);

  bool getHasWonDiagonal() => _prefs.getBool('hasWonDiagonal') ?? false;
  Future<void> setHasWonDiagonal(bool value) => _prefs.setBool('hasWonDiagonal', value);

  int? getDailyChallengeTime(int year, int month, int day) =>
      _prefs.getInt('daily_challenge_time_$year' '_' '$month' '_' '$day');
  Future<void> setDailyChallengeTime(int year, int month, int day, int value) =>
      _prefs.setInt('daily_challenge_time_$year' '_' '$month' '_' '$day', value);
}
