import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/sudoku_puzzle.dart';
import '../utils/sudoku_generator.dart';
import '../theme/app_theme.dart';

class GameMove {
  final int row;
  final int col;
  final int previousValue;
  final Set<int> previousNotes;

  const GameMove({
    required this.row,
    required this.col,
    required this.previousValue,
    required this.previousNotes,
  });
}

enum HapticFeedbackType {
  light,
  medium,
  heavy,
}

class GameProvider extends ChangeNotifier {
  // ── Puzzle State ──────────────────────────────────────────────────────────
  SudokuPuzzle? _puzzle;
  late List<List<SudokuCell>> _cells;
  int? _selectedRow;
  int? _selectedCol;
  bool _notesMode = false;
  final List<GameMove> _undoStack = [];
  static const int _maxUndoSteps = 20;

  // ── Variants & Modes ──────────────────────────────────────────────────────
  SudokuVariant _activeVariant = SudokuVariant.standard;
  ChallengeMode _activeChallengeMode = ChallengeMode.standard;

  int _timedSecondsRemaining = 0;
  bool _timedOut = false;
  int _notesUsedInGame = 0;

  // ── Timer ─────────────────────────────────────────────────────────────────
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isPaused = false;
  bool _isComplete = false;

  // ── Settings ──────────────────────────────────────────────────────────────
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  int _hintsRemaining = 3;
  int _mistakes = 0;
  bool _isPremiumUnlocked = false;
  bool _isSubscribed = false;

  // ── Dynamic Theme & Accessibility Settings ────────────────────────────────
  GameTheme _activeTheme = GameTheme.classicNoir;
  bool _highContrastEnabled = false;
  bool _largeFontEnabled = false;
  bool _animationsEnabled = true;

  // ── Stats & Achievements ──────────────────────────────────────────────────
  int _totalSolved = 0;
  int _dailyStreak = 0;
  final Map<Difficulty, int> _bestTimes = {};
  final Set<String> _achievements = {};
  bool _hasWonMini = false;
  bool _hasWonDiagonal = false;

  // ── Daily Challenge Scores ────────────────────────────────────────────────
  int? _dailyChallengeTime;

  // ── Audio Players ──────────────────────────────────────────────────────────
  final Map<String, AudioPlayer> _audioPlayers = {};

  // Getters
  SudokuPuzzle? get puzzle => _puzzle;
  List<List<SudokuCell>>? get cells => _puzzle != null ? _cells : null;
  int? get selectedRow => _selectedRow;
  int? get selectedCol => _selectedCol;
  bool get notesMode => _notesMode;
  int get elapsedSeconds => _elapsedSeconds;
  bool get isPaused => _isPaused;
  bool get isComplete => _isComplete;
  bool get soundEnabled => _soundEnabled;
  bool get hapticsEnabled => _hapticsEnabled;
  int get hintsRemaining => _hintsRemaining;
  int get mistakes => _mistakes;
  int get totalSolved => _totalSolved;
  int get dailyStreak => _dailyStreak;
  Map<Difficulty, int> get bestTimes => _bestTimes;
  bool get canUndo => _undoStack.isNotEmpty;
  int get undoCount => _undoStack.length;
  int get maxUndoSteps => _maxUndoSteps;

  GameTheme get activeTheme => _activeTheme;
  bool get highContrastEnabled => _highContrastEnabled;
  bool get largeFontEnabled => _largeFontEnabled;
  bool get animationsEnabled => _animationsEnabled;

  SudokuVariant get activeVariant => _activeVariant;
  ChallengeMode get activeChallengeMode => _activeChallengeMode;
  int get timedSecondsRemaining => _timedSecondsRemaining;
  bool get timedOut => _timedOut;
  Set<String> get achievements => _achievements;
  int? get dailyChallengeTime => _dailyChallengeTime;
  bool get isPremiumUnlocked => _isPremiumUnlocked;
  bool get isSubscribed => _isSubscribed;

  int get gridSize => _activeVariant == SudokuVariant.mini ? 4 : 9;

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
    if (_isPremiumUnlocked || _isSubscribed) return true;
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
    if (_puzzle == null) return gridSize;
    int count = 0;
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (_cells[r][c].value == num) count++;
      }
    }
    return gridSize - count;
  }

  String get timerLabel {
    if (_activeChallengeMode == ChallengeMode.timed) {
      final m = (_timedSecondsRemaining ~/ 60).toString().padLeft(2, '0');
      final s = (_timedSecondsRemaining % 60).toString().padLeft(2, '0');
      return '$m:$s';
    }
    final m = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── Init ──────────────────────────────────────────────────────────────────
  GameProvider() {
    _initAudio();
    _loadSettings();
  }

  void _initAudio() {
    for (final sound in ['tap', 'correct', 'error', 'complete', 'undo', 'erase', 'notes', 'hint']) {
      final player = AudioPlayer();
      player.setPlayerMode(PlayerMode.lowLatency);
      player.setSource(AssetSource('audio/$sound.wav'));
      _audioPlayers[sound] = player;
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool('sound') ?? true;
    _hapticsEnabled = prefs.getBool('haptics') ?? true;
    _totalSolved = prefs.getInt('totalSolved') ?? 0;
    _dailyStreak = prefs.getInt('dailyStreak') ?? 0;
    
    final themeIdx = prefs.getInt('themeIndex') ?? 0;
    _activeTheme = GameTheme.values[themeIdx < GameTheme.values.length ? themeIdx : 0];
    _highContrastEnabled = prefs.getBool('highContrast') ?? false;
    _largeFontEnabled = prefs.getBool('largeFont') ?? false;
    _animationsEnabled = prefs.getBool('animations') ?? true;

    for (final d in Difficulty.values) {
      final t = prefs.getInt('best_${d.name}');
      if (t != null) _bestTimes[d] = t;
    }

    final savedAchievements = prefs.getStringList('unlocked_achievements') ?? [];
    _achievements.clear();
    _achievements.addAll(savedAchievements);

    _hasWonMini = prefs.getBool('hasWonMini') ?? false;
    _hasWonDiagonal = prefs.getBool('hasWonDiagonal') ?? false;
    _isPremiumUnlocked = prefs.getBool('isPremiumUnlocked') ?? false;
    _isSubscribed = prefs.getBool('isSubscribed') ?? false;

    final now = DateTime.now();
    _dailyChallengeTime = prefs.getInt('daily_challenge_time_${now.year}_${now.month}_${now.day}');

    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound', _soundEnabled);
    await prefs.setBool('haptics', _hapticsEnabled);
    await prefs.setInt('totalSolved', _totalSolved);
    await prefs.setInt('dailyStreak', _dailyStreak);
    await prefs.setInt('themeIndex', _activeTheme.index);
    await prefs.setBool('highContrast', _highContrastEnabled);
    await prefs.setBool('largeFont', _largeFontEnabled);
    await prefs.setBool('animations', _animationsEnabled);
    for (final entry in _bestTimes.entries) {
      await prefs.setInt('best_${entry.key.name}', entry.value);
    }
    await prefs.setStringList('unlocked_achievements', _achievements.toList());
    await prefs.setBool('hasWonMini', _hasWonMini);
    await prefs.setBool('hasWonDiagonal', _hasWonDiagonal);
    await prefs.setBool('isPremiumUnlocked', _isPremiumUnlocked);
    await prefs.setBool('isSubscribed', _isSubscribed);
  }

  void _playSound(String name) {
    if (_soundEnabled) {
      final player = _audioPlayers[name];
      if (player != null) {
        player.seek(Duration.zero);
        player.resume();
      }
    }
  }

  void _triggerHaptic(HapticFeedbackType type) {
    if (_hapticsEnabled) {
      switch (type) {
        case HapticFeedbackType.light:
          HapticFeedback.lightImpact();
          break;
        case HapticFeedbackType.medium:
          HapticFeedback.mediumImpact();
          break;
        case HapticFeedbackType.heavy:
          HapticFeedback.heavyImpact();
          break;
      }
    }
  }

  // ── Game Start ────────────────────────────────────────────────────────────
  void startGame(Difficulty difficulty, {
    SudokuVariant variant = SudokuVariant.standard,
    ChallengeMode challengeMode = ChallengeMode.standard,
  }) {
    _activeVariant = variant;
    _activeChallengeMode = challengeMode;
    _puzzle = SudokuGenerator.generate(difficulty, variant: variant, challengeMode: challengeMode);
    _initState();
  }

  void startDaily() {
    _activeVariant = SudokuVariant.standard;
    _activeChallengeMode = ChallengeMode.standard;
    _puzzle = SudokuGenerator.daily();
    _initState();
  }

  void _initState() {
    _cells = _puzzle!.cells
        .map((row) => row.map((c) => SudokuCell(
              value: c.value,
              isGiven: c.isGiven,
            )).toList())
        .toList();
    _selectedRow = null;
    _selectedCol = null;
    _notesMode = false;
    _undoStack.clear();
    _elapsedSeconds = 0;
    _isPaused = false;
    _isComplete = false;
    _hintsRemaining = _activeChallengeMode == ChallengeMode.noHints ? 0 : 3;
    _mistakes = 0;
    _notesUsedInGame = 0;
    _timedOut = false;

    if (_activeChallengeMode == ChallengeMode.timed) {
      _timedSecondsRemaining = _activeVariant == SudokuVariant.mini ? 300 : 900;
    } else {
      _timedSecondsRemaining = 0;
    }

    _startTimer();
    notifyListeners();
  }

  // ── Timer ─────────────────────────────────────────────────────────────────
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isPaused && !_isComplete) {
        if (_activeChallengeMode == ChallengeMode.timed) {
          _timedSecondsRemaining--;
          _elapsedSeconds++;
          if (_timedSecondsRemaining <= 0) {
            _timedOut = true;
            _isComplete = true;
            _timer?.cancel();
            _playSound('error');
            _triggerHaptic(HapticFeedbackType.heavy);
            notifyListeners();
          }
        } else {
          _elapsedSeconds++;
        }
        notifyListeners();
      }
    });
  }

  void pauseGame() {
    _isPaused = true;
    notifyListeners();
  }

  void resumeGame() {
    _isPaused = false;
    notifyListeners();
  }

  // ── Cell Selection ────────────────────────────────────────────────────────
  void selectCell(int row, int col) {
    if (row < 0 || row >= gridSize || col < 0 || col >= gridSize) return;
    _selectedRow = row;
    _selectedCol = col;
    _playSound('tap');
    _triggerHaptic(HapticFeedbackType.light);
    notifyListeners();
  }

  bool isCellSelected(int row, int col) =>
      _selectedRow == row && _selectedCol == col;

  bool isCellHighlighted(int row, int col) {
    if (_selectedRow == null || _selectedCol == null) return false;
    final boxSize = gridSize == 4 ? 2 : 3;
    return row == _selectedRow ||
        col == _selectedCol ||
        (row ~/ boxSize == _selectedRow! ~/ boxSize && col ~/ boxSize == _selectedCol! ~/ boxSize);
  }

  bool isSameNumber(int row, int col) {
    if (_selectedRow == null || _selectedCol == null) return false;
    final selVal = _cells[_selectedRow!][_selectedCol!].value;
    return selVal != 0 && _cells[row][col].value == selVal;
  }

  bool isCellError(int row, int col) {
    if (_puzzle == null) return false;
    final cell = _cells[row][col];
    if (cell.value == 0 || cell.isGiven) return false;
    return cell.value != _puzzle!.solution[row][col];
  }

  // ── Number Input ──────────────────────────────────────────────────────────
  void enterNumber(int num) {
    if (_selectedRow == null || _selectedCol == null) return;
    if (num < 1 || num > gridSize) return;
    final cell = _cells[_selectedRow!][_selectedCol!];
    if (cell.isGiven) return;

    _undoStack.add(GameMove(
      row: _selectedRow!,
      col: _selectedCol!,
      previousValue: cell.value,
      previousNotes: Set.from(cell.notes),
    ));
    if (_undoStack.length > _maxUndoSteps) _undoStack.removeAt(0);

    if (_notesMode) {
      final newNotes = Set<int>.from(cell.notes);
      if (newNotes.contains(num)) {
        newNotes.remove(num);
      } else {
        newNotes.add(num);
        _notesUsedInGame++;
      }
      _cells[_selectedRow!][_selectedCol!] =
          cell.copyWith(value: 0, notes: newNotes);
      _playSound('tap');
      _triggerHaptic(HapticFeedbackType.light);
    } else {
      _cells[_selectedRow!][_selectedCol!] =
          cell.copyWith(value: num, notes: {});
      // Check for mistake
      if (num != _puzzle!.solution[_selectedRow!][_selectedCol!]) {
        _mistakes++;
        _playSound('error');
        _triggerHaptic(HapticFeedbackType.medium);
      } else {
        _playSound('correct');
        _triggerHaptic(HapticFeedbackType.light);
        _checkCompletion();
      }
    }
    notifyListeners();
  }

  void eraseCell() {
    if (_selectedRow == null || _selectedCol == null) return;
    final cell = _cells[_selectedRow!][_selectedCol!];
    if (cell.isGiven || (cell.value == 0 && cell.notes.isEmpty)) return;

    _undoStack.add(GameMove(
      row: _selectedRow!,
      col: _selectedCol!,
      previousValue: cell.value,
      previousNotes: Set.from(cell.notes),
    ));
    if (_undoStack.length > _maxUndoSteps) _undoStack.removeAt(0);
    _cells[_selectedRow!][_selectedCol!] =
        cell.copyWith(value: 0, notes: {});
    _playSound('erase');
    _triggerHaptic(HapticFeedbackType.light);
    notifyListeners();
  }

  void undo() {
    if (!canUndo) return;
    final move = _undoStack.removeLast();
    _cells[move.row][move.col] = SudokuCell(
      value: move.previousValue,
      isGiven: _cells[move.row][move.col].isGiven,
      notes: move.previousNotes,
    );
    _playSound('undo');
    _triggerHaptic(HapticFeedbackType.light);
    notifyListeners();
  }

  void toggleNotesMode() {
    _notesMode = !_notesMode;
    _playSound('notes');
    _triggerHaptic(HapticFeedbackType.light);
    notifyListeners();
  }

  void useHint() {
    if (_hintsRemaining <= 0) return;
    final emptyCells = <List<int>>[];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (!_cells[r][c].isGiven &&
            _cells[r][c].value != _puzzle!.solution[r][c]) {
          emptyCells.add([r, c]);
        }
      }
    }
    if (emptyCells.isEmpty) return;
    emptyCells.shuffle();
    final target = emptyCells.first;
    final r = target[0];
    final c = target[1];
    _undoStack.add(GameMove(
      row: r,
      col: c,
      previousValue: _cells[r][c].value,
      previousNotes: Set.from(_cells[r][c].notes),
    ));
    _cells[r][c] = SudokuCell(
      value: _puzzle!.solution[r][c],
      isGiven: false,
      notes: {},
    );
    _selectedRow = r;
    _selectedCol = c;
    _hintsRemaining--;
    _playSound('hint');
    _triggerHaptic(HapticFeedbackType.light);
    _checkCompletion();
    notifyListeners();
  }

  // ── Completion ────────────────────────────────────────────────────────────
  void _checkCompletion() {
    final size = gridSize;
    // Check using cells values
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (_cells[r][c].value != _puzzle!.solution[r][c]) return;
      }
    }

    _isComplete = true;
    _timer?.cancel();
    _totalSolved++;
    _dailyStreak++;

    // Calculate/save stats
    final diff = _puzzle!.difficulty;
    if (!_bestTimes.containsKey(diff) || _elapsedSeconds < _bestTimes[diff]!) {
      _bestTimes[diff] = _elapsedSeconds;
    }

    // Save Daily challenge stats
    final now = DateTime.now();
    
    // We can tag daily if generator is called as daily
    // Let's just track daily score on success of a daily challenge
    // We'll mark dailyChallengeTime to show in daily leaderboards
    _dailyChallengeTime = _elapsedSeconds;
    SharedPreferences.getInstance().then((prefs) {
      prefs.setInt('daily_challenge_time_${now.year}_${now.month}_${now.day}', _elapsedSeconds);
    });

    // Check and trigger achievements
    _checkAndUnlockAchievements();

    _saveSettings();
    _playSound('complete');
    _triggerHaptic(HapticFeedbackType.heavy);
    notifyListeners();
  }

  void _checkAndUnlockAchievements() {
    if (gridSize == 9) {
      // 1. Flawless Run
      if (_mistakes == 0) {
        _unlockAchievement('flawless');
      }
      // 2. Speed Demon
      if (_elapsedSeconds < 300) {
        _unlockAchievement('speed_demon');
      }
      // 3. Pencil Master
      if (_notesUsedInGame >= 15) {
        _unlockAchievement('pencil_master');
      }
    }

    // 4. Explorer
    if (_activeVariant == SudokuVariant.mini) {
      _hasWonMini = true;
    }
    if (_activeVariant == SudokuVariant.diagonal) {
      _hasWonDiagonal = true;
    }
    if (_hasWonMini && _hasWonDiagonal) {
      _unlockAchievement('explorer');
    }
  }

  void _unlockAchievement(String id) {
    if (!_achievements.contains(id)) {
      _achievements.add(id);
    }
  }

  bool get isNewRecord {
    final diff = _puzzle!.difficulty;
    return _bestTimes[diff] == _elapsedSeconds;
  }

  // ── Settings ──────────────────────────────────────────────────────────────
  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    _saveSettings();
    notifyListeners();
  }

  void toggleHaptics() {
    _hapticsEnabled = !_hapticsEnabled;
    _saveSettings();
    notifyListeners();
  }

  void selectTheme(GameTheme theme) {
    if (isThemeUnlocked(theme)) {
      _activeTheme = theme;
      _saveSettings();
      notifyListeners();
    }
  }

  void toggleHighContrast() {
    _highContrastEnabled = !_highContrastEnabled;
    _saveSettings();
    notifyListeners();
  }

  void toggleLargeFont() {
    _largeFontEnabled = !_largeFontEnabled;
    _saveSettings();
    notifyListeners();
  }

  void toggleAnimations() {
    _animationsEnabled = !_animationsEnabled;
    _saveSettings();
    notifyListeners();
  }

  // ── Daily Global Leaderboard Generator ────────────────────────────────────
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

    // Sort ascending by time
    list.sort((a, b) => (a['time'] as int).compareTo(b['time'] as int));
    return list;
  }

  void purchasePremium() {
    _isPremiumUnlocked = true;
    _saveSettings();
    notifyListeners();
  }

  void purchaseSubscription() {
    _isSubscribed = true;
    _saveSettings();
    notifyListeners();
  }

  void cancelSubscription() {
    _isSubscribed = false;
    _saveSettings();
    notifyListeners();
  }

  void grantRewardedHint() {
    _hintsRemaining++;
    _playSound('hint');
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final player in _audioPlayers.values) {
      player.dispose();
    }
    super.dispose();
  }
}
