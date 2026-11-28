/// Difficulty levels mapped to number of cells removed from a complete board.
enum Difficulty { easy, medium, hard, expert }

extension DifficultyLabel on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'EASY';
      case Difficulty.medium:
        return 'MEDIUM';
      case Difficulty.hard:
        return 'HARD';
      case Difficulty.expert:
        return 'EXPERT';
    }
  }

  int get cluesCount {
    switch (this) {
      case Difficulty.easy:
        return 36;
      case Difficulty.medium:
        return 30;
      case Difficulty.hard:
        return 25;
      case Difficulty.expert:
        return 22;
    }
  }
}

enum SudokuVariant { standard, mini, diagonal }
enum ChallengeMode { standard, timed, noHints }

/// Represents a single cell on the grid.
class SudokuCell {
  final int value;       // 0 = empty
  final bool isGiven;   // pre-filled by puzzle
  final Set<int> notes; // pencil marks

  const SudokuCell({
    this.value = 0,
    this.isGiven = false,
    Set<int>? notes,
  }) : notes = notes ?? const {};

  SudokuCell copyWith({int? value, bool? isGiven, Set<int>? notes}) {
    return SudokuCell(
      value: value ?? this.value,
      isGiven: isGiven ?? this.isGiven,
      notes: notes ?? this.notes,
    );
  }
}

/// Represents a complete Sudoku puzzle with the solution.
class SudokuPuzzle {
  final List<List<SudokuCell>> cells;
  final List<List<int>> solution;
  final Difficulty difficulty;
  final SudokuVariant variant;
  final ChallengeMode challengeMode;

  const SudokuPuzzle({
    required this.cells,
    required this.solution,
    required this.difficulty,
    this.variant = SudokuVariant.standard,
    this.challengeMode = ChallengeMode.standard,
  });

  bool isComplete() {
    final size = variant == SudokuVariant.mini ? 4 : 9;
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (cells[r][c].value != solution[r][c]) return false;
      }
    }
    return true;
  }
}
