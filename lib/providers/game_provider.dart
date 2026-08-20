import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/sudoku_puzzle.dart';
import '../utils/sudoku_generator.dart';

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

  // ── Stats ─────────────────────────────────────────────────────────────────
  int _totalSolved = 0;
  int _dailyStreak = 0;
  final Map<Difficulty, int> _bestTimes = {};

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

  /// Returns how many times [num] still needs to be placed (9 - count already correct).
  int remainingCount(int num) {
    if (_puzzle == null) return 9;
    int count = 0;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (_cells[r][c].value == num) count++;
      }
    }
    return 9 - count;
  }

  String get timerLabel {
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
    for (final d in Difficulty.values) {
      final t = prefs.getInt('best_${d.name}');
      if (t != null) _bestTimes[d] = t;
    }
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound', _soundEnabled);
    await prefs.setBool('haptics', _hapticsEnabled);
    await prefs.setInt('totalSolved', _totalSolved);
    await prefs.setInt('dailyStreak', _dailyStreak);
    for (final entry in _bestTimes.entries) {
      await prefs.setInt('best_${entry.key.name}', entry.value);
    }
  }

  // Helper for playing sounds
  void _playSound(String name) {
    if (_soundEnabled) {
      final player = _audioPlayers[name];
      if (player != null) {
        player.seek(Duration.zero);
        player.resume();
      }
    }
  }

  // Helper for triggering haptics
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
  void startGame(Difficulty difficulty) {
    _puzzle = SudokuGenerator.generate(difficulty);
    _initState();
  }

  void startDaily() {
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
    _hintsRemaining = 3;
    _mistakes = 0;
    _startTimer();
    notifyListeners();
  }

  // ── Timer ─────────────────────────────────────────────────────────────────
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isPaused && !_isComplete) {
        _elapsedSeconds++;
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
    _selectedRow = row;
    _selectedCol = col;
    _playSound('tap');
    _triggerHaptic(HapticFeedbackType.light);
    notifyListeners();
  }

  bool isCellSelected(int row, int col) =>
      _selectedRow == row && _selectedCol == col;

  bool isCellHighlighted(int row, int col) {
    if (_selectedRow == null) return false;
    return row == _selectedRow ||
        col == _selectedCol ||
        (row ~/ 3 == _selectedRow! ~/ 3 && col ~/ 3 == _selectedCol! ~/ 3);
  }

  bool isSameNumber(int row, int col) {
    if (_selectedRow == null) return false;
    final selVal = _cells[_selectedRow!][_selectedCol!].value;
    return selVal != 0 && _cells[row][col].value == selVal;
  }

  bool isCellError(int row, int col) {
    final cell = _cells[row][col];
    if (cell.value == 0 || cell.isGiven) return false;
    return cell.value != _puzzle!.solution[row][col];
  }

  // ── Number Input ──────────────────────────────────────────────────────────
  void enterNumber(int num) {
    if (_selectedRow == null || _selectedCol == null) return;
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
    // Find a random empty or wrong cell
    final emptyCells = <List<int>>[];
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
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
    if (_puzzle!.isComplete() == false) {
      // Custom check using _cells
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          if (_cells[r][c].value != _puzzle!.solution[r][c]) return;
        }
      }
    }
    // All cells correct
    bool allCorrect = true;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (_cells[r][c].value != _puzzle!.solution[r][c]) {
          allCorrect = false;
          break;
        }
      }
    }
    if (!allCorrect) return;

    _isComplete = true;
    _timer?.cancel();
    _totalSolved++;
    _dailyStreak++;

    final diff = _puzzle!.difficulty;
    if (!_bestTimes.containsKey(diff) || _elapsedSeconds < _bestTimes[diff]!) {
      _bestTimes[diff] = _elapsedSeconds;
    }
    _saveSettings();
    _playSound('complete');
    _triggerHaptic(HapticFeedbackType.heavy);
    notifyListeners();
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

  @override
  void dispose() {
    _timer?.cancel();
    for (final player in _audioPlayers.values) {
      player.dispose();
    }
    super.dispose();
  }
}
