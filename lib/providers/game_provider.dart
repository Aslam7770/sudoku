import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sudoku_puzzle.dart';
import '../models/sudoku_game.dart';
import '../repositories/settings_repository.dart';
import '../managers/audio_manager.dart';
import '../services/analytics_service.dart';
import '../services/cloud_sync_service.dart';
import '../utils/sudoku_generator.dart';
import '../theme/app_theme.dart';

enum HapticFeedbackType { light, medium }

// Top-level function for background isolate puzzle generation
SudokuPuzzle _generateSudokuIsolate(Map<String, dynamic> args) {
  final difficulty = args['difficulty'] as Difficulty;
  final variant = args['variant'] as SudokuVariant;
  final challengeMode = args['challengeMode'] as ChallengeMode;
  return SudokuGenerator.generate(difficulty, variant: variant, challengeMode: challengeMode);
}

class GameProvider extends ChangeNotifier {
  // ── Collaborators ────────────────────────────────────────────────────────
  late SettingsRepository _settingsRepo;
  final AudioManager _audioManager = AudioManager();
  final AnalyticsService _analytics = AnalyticsService();
  final CloudSyncService _cloudSync = CloudSyncService();
  final SudokuGame _game = SudokuGame();

  // ── Settings States ──────────────────────────────────────────────────────
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  GameTheme _activeTheme = GameTheme.classicNoir;
  bool _highContrastEnabled = false;
  bool _largeFontEnabled = false;
  bool _animationsEnabled = true;

  // ── Stats States ─────────────────────────────────────────────────────────
  int _totalSolved = 0;
  int _dailyStreak = 0;
  final Map<Difficulty, int> _bestTimes = {};
  final Set<String> _achievements = {};
  bool _hasWonMini = false;
  bool _hasWonDiagonal = false;
  int? _dailyChallengeTime;



  // ── UI States ────────────────────────────────────────────────────────────
  bool _isGenerating = false;
  bool _isNewRecord = false;
  Timer? _timer;
  SudokuVariant _activeVariant = SudokuVariant.standard;
  ChallengeMode _activeChallengeMode = ChallengeMode.standard;

  // ── Constructor ──────────────────────────────────────────────────────────
  GameProvider() {
    ensureInitialized();
  }

  Future<void>? _initFuture;

  Future<void> ensureInitialized() async {
    _initFuture ??= _init();
    return _initFuture;
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _settingsRepo = SettingsRepository(prefs);
    _audioManager.initEssential();
    await _loadSettings();
  }

  // ── Getters ──────────────────────────────────────────────────────────────
  SudokuPuzzle? get puzzle => _game.puzzle;
  List<List<SudokuCell>>? get cells => _game.puzzle != null ? _game.cells : null;
  int? get selectedRow => _game.selectedRow;
  int? get selectedCol => _game.selectedCol;
  bool get notesMode => _game.notesMode;
  int get elapsedSeconds => _game.elapsedSeconds;
  bool get isPaused => _game.isPaused;
  bool get isComplete => _game.isComplete;
  int get mistakes => _game.mistakes;
  int get hintsRemaining => _game.hintsRemaining;
  bool get timedOut => _game.timedOut;
  int get timedSecondsRemaining => _game.timedSecondsRemaining;
  bool get canUndo => _game.undoStack.isNotEmpty;
  int get undoCount => _game.undoStack.length;
  int get maxUndoSteps => _game.maxUndoSteps;

  bool get soundEnabled => _soundEnabled;
  bool get hapticsEnabled => _hapticsEnabled;
  GameTheme get activeTheme => _activeTheme;
  bool get highContrastEnabled => _highContrastEnabled;
  bool get largeFontEnabled => _largeFontEnabled;
  bool get animationsEnabled => _animationsEnabled;

  int get totalSolved => _totalSolved;
  int get dailyStreak => _dailyStreak;
  Map<Difficulty, int> get bestTimes => _bestTimes;
  Set<String> get achievements => _achievements;
  int? get dailyChallengeTime => _dailyChallengeTime;

  bool get isNewRecord => _isNewRecord;

  bool get isGenerating => _isGenerating;
  SyncState get syncState => _cloudSync.state;
  SudokuVariant get activeVariant => _activeVariant;
  ChallengeMode get activeChallengeMode => _activeChallengeMode;
  int get gridSize => _game.gridSize;

  ThemePalette get palette {
    if (_highContrastEnabled) {
      return ThemePalette.classic.toHighContrast();
    }
    switch (_activeTheme) {
      case GameTheme.classicNoir:
        return ThemePalette.classic;
      case GameTheme.sepiaNoir:
        return ThemePalette.sepia;
      case GameTheme.neonNoir:
        return ThemePalette.neon;
      case GameTheme.gradientNoir:
        return ThemePalette.gradient;
    }
  }

  bool isThemeUnlocked(GameTheme theme) {
    switch (theme) {
      case GameTheme.classicNoir:
        return true;
      case GameTheme.sepiaNoir:
        return _totalSolved >= 1;
      case GameTheme.neonNoir:
        return _totalSolved >= 3;
      case GameTheme.gradientNoir:
        return _totalSolved >= 5;
    }
  }

  int remainingCount(int num) {
    if (_game.puzzle == null) return gridSize;
    int count = 0;
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (_game.cells[r][c].value == num) count++;
      }
    }
    return gridSize - count;
  }

  // ── Settings Operations ──────────────────────────────────────────────────
  Future<void> _loadSettings() async {
    _soundEnabled = _settingsRepo.getSoundEnabled();
    _audioManager.setSoundEnabled(_soundEnabled);
    _hapticsEnabled = _settingsRepo.getHapticsEnabled();

    _totalSolved = _settingsRepo.getTotalSolved();
    _dailyStreak = _settingsRepo.getDailyStreak();
    
    final themeIdx = _settingsRepo.getThemeIndex();
    _activeTheme = GameTheme.values[themeIdx < GameTheme.values.length ? themeIdx : 0];
    _highContrastEnabled = _settingsRepo.getHighContrastEnabled();
    _largeFontEnabled = _settingsRepo.getLargeFontEnabled();
    _animationsEnabled = _settingsRepo.getAnimationsEnabled();

    for (final d in Difficulty.values) {
      final t = _settingsRepo.getBestTime(d);
      if (t != null) _bestTimes[d] = t;
    }

    final savedAchievements = _settingsRepo.getUnlockedAchievements();
    _achievements.clear();
    _achievements.addAll(savedAchievements);

    _hasWonMini = _settingsRepo.getHasWonMini();
    _hasWonDiagonal = _settingsRepo.getHasWonDiagonal();

    final now = DateTime.now();
    _dailyChallengeTime = _settingsRepo.getDailyChallengeTime(now.year, now.month, now.day);

    notifyListeners();
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    _audioManager.setSoundEnabled(_soundEnabled);
    _settingsRepo.setSoundEnabled(_soundEnabled);
    notifyListeners();
  }

  void toggleHaptics() {
    _hapticsEnabled = !_hapticsEnabled;
    _settingsRepo.setHapticsEnabled(_hapticsEnabled);
    notifyListeners();
  }

  void selectTheme(GameTheme theme) {
    if (isThemeUnlocked(theme)) {
      _activeTheme = theme;
      _settingsRepo.setThemeIndex(theme.index);
      notifyListeners();
    }
  }

  void toggleHighContrast() {
    _highContrastEnabled = !_highContrastEnabled;
    _settingsRepo.setHighContrastEnabled(_highContrastEnabled);
    notifyListeners();
  }

  void toggleLargeFont() {
    _largeFontEnabled = !_largeFontEnabled;
    _settingsRepo.setLargeFontEnabled(_largeFontEnabled);
    notifyListeners();
  }

  void toggleAnimations() {
    _animationsEnabled = !_animationsEnabled;
    _settingsRepo.setAnimationsEnabled(_animationsEnabled);
    notifyListeners();
  }

  // ── Gameplay Actions ─────────────────────────────────────────────────────
  Future<void> startGame(Difficulty difficulty, {
    SudokuVariant variant = SudokuVariant.standard,
    ChallengeMode challengeMode = ChallengeMode.standard,
  }) async {
    await ensureInitialized();
    _isGenerating = true;
    _isNewRecord = false;
    _activeVariant = variant;
    _activeChallengeMode = challengeMode;
    notifyListeners();

    SudokuPuzzle puzzle;
    if (kDebugMode) {
      // Generate directly on main thread in debug mode to avoid isolate/debugger spawning issues
      puzzle = SudokuGenerator.generate(
        difficulty,
        variant: variant,
        challengeMode: challengeMode,
      );
    } else {
      try {
        // Generate puzzle in separate Isolate using compute in production
        puzzle = await compute(_generateSudokuIsolate, {
          'difficulty': difficulty,
          'variant': variant,
          'challengeMode': challengeMode,
        });
      } catch (e) {
        // Fallback to main thread generation if Isolate computation fails
        puzzle = SudokuGenerator.generate(
          difficulty,
          variant: variant,
          challengeMode: challengeMode,
        );
      }
    }

    _isGenerating = false;
    _game.init(puzzle, initialHints: challengeMode == ChallengeMode.noHints ? 0 : 3);
    _analytics.logPuzzleStart(difficulty, variant, challengeMode);
    _startTimer();
    notifyListeners();
  }

  Future<void> startDaily() async {
    await ensureInitialized();
    _activeVariant = SudokuVariant.standard;
    _activeChallengeMode = ChallengeMode.standard;
    _isNewRecord = false;
    final puzzle = SudokuGenerator.daily();
    _game.init(puzzle, initialHints: 3);
    _analytics.logPuzzleStart(Difficulty.medium, SudokuVariant.standard, ChallengeMode.standard);
    _startTimer();
    notifyListeners();
  }

  void selectCell(int row, int col) {
    _game.selectCell(row, col);
    _audioManager.playSound('tap');
    _triggerHaptic(HapticFeedbackType.light);
    notifyListeners();
  }

  bool isCellSelected(int row, int col) => _game.isCellSelected(row, col);
  bool isCellHighlighted(int row, int col) => _game.isCellHighlighted(row, col);
  bool isSameNumber(int row, int col) => _game.isSameNumber(row, col);
  bool isCellError(int row, int col) => _game.isCellError(row, col);

  void toggleNotesMode() {
    _game.toggleNotesMode();
    _audioManager.playSound('tap');
    notifyListeners();
  }

  void enterNumber(int num) {
    final sound = _game.enterNumber(num);
    if (sound != null) {
      _audioManager.playSound(sound);
      if (sound == 'error') {
        _triggerHaptic(HapticFeedbackType.medium);
      } else {
        _triggerHaptic(HapticFeedbackType.light);
        if (sound == 'correct') {
          _checkCompletion();
        }
      }
      notifyListeners();
    }
  }

  void eraseCell() {
    if (_game.eraseCell()) {
      _audioManager.playSound('erase');
      _triggerHaptic(HapticFeedbackType.light);
      notifyListeners();
    }
  }

  void undo() {
    if (_game.undo()) {
      _audioManager.playSound('undo');
      notifyListeners();
    }
  }

  void useHint() {
    if (_game.hintsRemaining <= 0) return;
    if (_game.selectedRow == null || _game.selectedCol == null) return;

    final r = _game.selectedRow!;
    final c = _game.selectedCol!;
    final cell = _game.cells[r][c];
    if (cell.isGiven || cell.value == _game.puzzle!.solution[r][c]) return;

    _game.hintsRemaining--;
    _analytics.logHintUsed(_game.hintsRemaining);

    _game.cells[r][c] = cell.copyWith(
      value: _game.puzzle!.solution[r][c],
      notes: {},
    );
    _audioManager.playSound('hint');
    _triggerHaptic(HapticFeedbackType.light);
    _checkCompletion();
    notifyListeners();
  }

  void grantRewardedHint() {
    _game.hintsRemaining++;
    _audioManager.playSound('hint');
    notifyListeners();
  }

  void pauseGame() {
    _game.isPaused = true;
    _timer?.cancel();
    notifyListeners();
  }

  void resumeGame() {
    _game.isPaused = false;
    _startTimer();
    notifyListeners();
  }



  // ── Cloud Sync Trigger ───────────────────────────────────────────────────
  Future<void> triggerCloudSync() async {
    notifyListeners(); // sets sync state in UI to syncing
    await _cloudSync.syncStatsToCloud(
      totalSolved: _totalSolved,
      dailyStreak: _dailyStreak,
      achievements: _achievements,
    );
    notifyListeners(); // sets sync state to success
  }

  // ── Internal Helpers ─────────────────────────────────────────────────────
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_game.isPaused || _game.isComplete) {
        _timer?.cancel();
        return;
      }
      _game.elapsedSeconds++;

      if (_game.puzzle?.challengeMode == ChallengeMode.timed) {
        if (_game.timedSecondsRemaining > 0) {
          _game.timedSecondsRemaining--;
        } else {
          _timer?.cancel();
          _game.timedOut = true;
          _game.isComplete = true;
          _game.isPaused = true;
          _audioManager.playSound('fail');
          _analytics.logPuzzleAbandoned(_game.puzzle!.difficulty, _game.elapsedSeconds, 0);
        }
      }
      notifyListeners();
    });
  }

  void _checkCompletion() {
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (_game.cells[r][c].value != _game.puzzle!.solution[r][c]) return;
      }
    }

    _game.isComplete = true;
    _game.isPaused = true;
    _game.selectedRow = null;
    _game.selectedCol = null;
    _timer?.cancel();
    _totalSolved++;
    _dailyStreak++;
    _settingsRepo.setTotalSolved(_totalSolved);
    _settingsRepo.setDailyStreak(_dailyStreak);

    final diff = _game.puzzle!.difficulty;
    if (!_bestTimes.containsKey(diff) || _game.elapsedSeconds < _bestTimes[diff]!) {
      _bestTimes[diff] = _game.elapsedSeconds;
      _isNewRecord = true;
      _settingsRepo.setBestTime(diff, _game.elapsedSeconds);
    } else {
      _isNewRecord = false;
    }

    final now = DateTime.now();
    _dailyChallengeTime = _game.elapsedSeconds;
    _settingsRepo.setDailyChallengeTime(now.year, now.month, now.day, _game.elapsedSeconds);

    _checkAchievements();
    _cloudSync.syncStatsToCloud(
      totalSolved: _totalSolved,
      dailyStreak: _dailyStreak,
      achievements: _achievements,
    );
    _analytics.logPuzzleComplete(diff, _game.elapsedSeconds, 3 - _game.hintsRemaining, _game.mistakes);

    _audioManager.playSound('win');
    _triggerHaptic(HapticFeedbackType.medium);
  }

  void _checkAchievements() {
    final variant = _game.puzzle!.variant;
    final isNine = variant == SudokuVariant.standard || variant == SudokuVariant.diagonal;

    if (isNine && _game.mistakes == 0) {
      _unlockAchievement('flawless_run');
    }

    if (isNine && _game.elapsedSeconds < 300) {
      _unlockAchievement('speed_demon');
    }

    if (_game.notesUsedInGame >= 15) {
      _unlockAchievement('pencil_master');
    }

    if (variant == SudokuVariant.mini) {
      _hasWonMini = true;
      _settingsRepo.setHasWonMini(true);
    }
    if (variant == SudokuVariant.diagonal) {
      _hasWonDiagonal = true;
      _settingsRepo.setHasWonDiagonal(true);
    }

    if (_hasWonMini && _hasWonDiagonal) {
      _unlockAchievement('explorer');
    }
  }

  void _unlockAchievement(String id) {
    if (!_achievements.contains(id)) {
      _achievements.add(id);
      _settingsRepo.setUnlockedAchievements(_achievements.toList());
    }
  }

  void _triggerHaptic(HapticFeedbackType type) {
    if (!_hapticsEnabled) return;
    switch (type) {
      case HapticFeedbackType.light:
        HapticFeedback.lightImpact();
        break;
      case HapticFeedbackType.medium:
        HapticFeedback.mediumImpact();
        break;
    }
  }

  String get timerLabel {
    final s = _game.puzzle?.challengeMode == ChallengeMode.timed
        ? _game.timedSecondsRemaining
        : _game.elapsedSeconds;
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  List<Map<String, dynamic>> generateDailyLeaderboard() {
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    final rand = Random(seed);

    final mockNames = [
      'Inspector Noir',
      'Shadow Solver',
      'Silent Knight',
      'Code Breaker',
      'Chrono Agent',
      'Monochrome Eye',
      'Fog Tracker',
    ];

    // Generate times between 200s and 600s
    final list = List.generate(5, (i) {
      final t = 200 + rand.nextInt(320);
      return {
        'name': mockNames[i % mockNames.length],
        'time': t,
        'isUser': false,
      };
    });

    if (_dailyChallengeTime != null) {
      list.add({
        'name': 'YOU',
        'time': _dailyChallengeTime!,
        'isUser': true,
      });
    }

    list.sort((a, b) => (a['time'] as int).compareTo(b['time'] as int));
    return list;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioManager.dispose();
    super.dispose();
  }
}
