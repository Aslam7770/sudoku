import 'dart:math';
import '../models/sudoku_puzzle.dart';

/// Generates valid, uniquely-solvable Sudoku puzzles for standard, mini 4x4, and diagonal variants.
class SudokuGenerator {
  static final Random _rng = Random();

  /// Generate a puzzle of the given difficulty and variant.
  static SudokuPuzzle generate(Difficulty difficulty, {
    SudokuVariant variant = SudokuVariant.standard,
    ChallengeMode challengeMode = ChallengeMode.standard,
  }) {
    final size = variant == SudokuVariant.mini ? 4 : 9;
    final clues = _getCluesCount(difficulty, variant);

    // Build a complete valid board
    final board = _generateCompleteBoard(variant);

    // Copy the solution
    final solution = List.generate(size, (r) => List<int>.from(board[r]));

    // Remove cells to create puzzle
    final puzzle = _digHoles(board, clues, variant);

    final cells = List.generate(
      size,
      (r) => List.generate(
        size,
        (c) => SudokuCell(
          value: puzzle[r][c],
          isGiven: puzzle[r][c] != 0,
        ),
      ),
    );

    return SudokuPuzzle(
      cells: cells,
      solution: solution,
      difficulty: difficulty,
      variant: variant,
      challengeMode: challengeMode,
    );
  }

  static int _getCluesCount(Difficulty difficulty, SudokuVariant variant) {
    if (variant == SudokuVariant.mini) {
      switch (difficulty) {
        case Difficulty.easy:
          return 10;
        case Difficulty.medium:
          return 8;
        case Difficulty.hard:
          return 6;
        case Difficulty.expert:
          return 5;
      }
    }
    return difficulty.cluesCount;
  }

  // ── Board generation ─────────────────────────────────────────────────────

  static List<List<int>> _generateCompleteBoard(SudokuVariant variant) {
    final size = variant == SudokuVariant.mini ? 4 : 9;
    final board = List.generate(size, (_) => List.filled(size, 0));
    _fillBoard(board, variant);
    return board;
  }

  static bool _fillBoard(List<List<int>> board, SudokuVariant variant) {
    final size = variant == SudokuVariant.mini ? 4 : 9;
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (board[r][c] == 0) {
          final nums = List.generate(size, (i) => i + 1)..shuffle(_rng);
          for (final n in nums) {
            if (_isValid(board, r, c, n, variant)) {
              board[r][c] = n;
              if (_fillBoard(board, variant)) return true;
              board[r][c] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  static bool _isValid(List<List<int>> board, int row, int col, int num, SudokuVariant variant) {
    final size = variant == SudokuVariant.mini ? 4 : 9;

    // Row check
    for (int c = 0; c < size; c++) {
      if (board[row][c] == num && c != col) return false;
    }

    // Column check
    for (int r = 0; r < size; r++) {
      if (board[r][col] == num && r != row) return false;
    }

    // Box check
    final boxSize = variant == SudokuVariant.mini ? 2 : 3;
    final br = (row ~/ boxSize) * boxSize;
    final bc = (col ~/ boxSize) * boxSize;
    for (int r = br; r < br + boxSize; r++) {
      for (int c = bc; c < bc + boxSize; c++) {
        if (board[r][c] == num && (r != row || c != col)) return false;
      }
    }

    // Diagonal check
    if (variant == SudokuVariant.diagonal) {
      if (row == col) {
        for (int i = 0; i < 9; i++) {
          if (board[i][i] == num && i != row) return false;
        }
      }
      if (row == 8 - col) {
        for (int i = 0; i < 9; i++) {
          if (board[i][8 - i] == num && i != row) return false;
        }
      }
    }

    return true;
  }

  // ── Hole digging ──────────────────────────────────────────────────────────

  static List<List<int>> _digHoles(List<List<int>> solution, int clues, SudokuVariant variant) {
    final size = variant == SudokuVariant.mini ? 4 : 9;
    final totalCells = size * size;
    final board = List.generate(size, (r) => List<int>.from(solution[r]));
    final cells = List.generate(totalCells, (i) => i)..shuffle(_rng);
    int removed = 0;
    final target = totalCells - clues;

    for (final idx in cells) {
      if (removed >= target) break;
      final r = idx ~/ size;
      final c = idx % size;
      final backup = board[r][c];
      board[r][c] = 0;

      // Verify puzzle still has a unique solution
      if (_countSolutions(
            List.generate(size, (row) => List<int>.from(board[row])),
            0,
            variant,
          ) ==
          1) {
        removed++;
      } else {
        board[r][c] = backup;
      }
    }
    return board;
  }

  static int _countSolutions(List<List<int>> board, int count, SudokuVariant variant) {
    if (count > 1) return count;
    final size = variant == SudokuVariant.mini ? 4 : 9;
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (board[r][c] == 0) {
          for (int n = 1; n <= size; n++) {
            if (_isValid(board, r, c, n, variant)) {
              board[r][c] = n;
              count = _countSolutions(board, count, variant);
              board[r][c] = 0;
            }
          }
          return count;
        }
      }
    }
    return count + 1;
  }

  /// Generate a deterministic daily puzzle seeded by date.
  static SudokuPuzzle daily() {
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    final board = _generateCompleteBoardSeeded(seed);
    final solution = List.generate(9, (r) => List<int>.from(board[r]));
    final puzzle = _digHoles(board, Difficulty.medium.cluesCount, SudokuVariant.standard);
    final cells = List.generate(
      9,
      (r) => List.generate(
        9,
        (c) => SudokuCell(
          value: puzzle[r][c],
          isGiven: puzzle[r][c] != 0,
        ),
      ),
    );
    return SudokuPuzzle(
      cells: cells,
      solution: solution,
      difficulty: Difficulty.medium,
      variant: SudokuVariant.standard,
      challengeMode: ChallengeMode.standard,
    );
  }

  static List<List<int>> _generateCompleteBoardSeeded(int seed) {
    final rng = Random(seed);
    final board = List.generate(9, (_) => List.filled(9, 0));
    _fillBoardSeeded(board, rng);
    return board;
  }

  static bool _fillBoardSeeded(List<List<int>> board, Random rng) {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board[r][c] == 0) {
          final nums = List.generate(9, (i) => i + 1)..shuffle(rng);
          for (final n in nums) {
            if (_isValid(board, r, c, n, SudokuVariant.standard)) {
              board[r][c] = n;
              if (_fillBoardSeeded(board, rng)) return true;
              board[r][c] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }
}
