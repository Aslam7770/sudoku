import 'dart:math';
import '../models/sudoku_puzzle.dart';

/// Generates a valid, uniquely-solvable Sudoku puzzle.
class SudokuGenerator {
  static final Random _rng = Random();

  /// Generate a puzzle of the given difficulty.
  static SudokuPuzzle generate(Difficulty difficulty) {
    // Build a complete valid board
    final board = _generateCompleteBoard();

    // Copy the solution
    final solution = List.generate(9, (r) => List<int>.from(board[r]));

    // Remove cells to create puzzle
    final puzzle = _digHoles(board, difficulty.cluesCount);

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
      difficulty: difficulty,
    );
  }

  // ── Board generation ─────────────────────────────────────────────────────

  static List<List<int>> _generateCompleteBoard() {
    final board = List.generate(9, (_) => List.filled(9, 0));
    _fillBoard(board);
    return board;
  }

  static bool _fillBoard(List<List<int>> board) {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board[r][c] == 0) {
          final nums = List.generate(9, (i) => i + 1)..shuffle(_rng);
          for (final n in nums) {
            if (_isValid(board, r, c, n)) {
              board[r][c] = n;
              if (_fillBoard(board)) return true;
              board[r][c] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  static bool _isValid(List<List<int>> board, int row, int col, int num) {
    // Row check
    if (board[row].contains(num)) return false;
    // Column check
    for (int r = 0; r < 9; r++) {
      if (board[r][col] == num) return false;
    }
    // Box check
    final br = (row ~/ 3) * 3;
    final bc = (col ~/ 3) * 3;
    for (int r = br; r < br + 3; r++) {
      for (int c = bc; c < bc + 3; c++) {
        if (board[r][c] == num) return false;
      }
    }
    return true;
  }

  // ── Hole digging ──────────────────────────────────────────────────────────

  static List<List<int>> _digHoles(List<List<int>> solution, int clues) {
    final board = List.generate(9, (r) => List<int>.from(solution[r]));
    final cells = List.generate(81, (i) => i)..shuffle(_rng);
    int removed = 0;
    final target = 81 - clues;

    for (final idx in cells) {
      if (removed >= target) break;
      final r = idx ~/ 9;
      final c = idx % 9;
      final backup = board[r][c];
      board[r][c] = 0;

      // Verify puzzle still has unique solution
      if (_countSolutions(
            List.generate(9, (row) => List<int>.from(board[row])),
            0,
          ) ==
          1) {
        removed++;
      } else {
        board[r][c] = backup;
      }
    }
    return board;
  }

  static int _countSolutions(List<List<int>> board, int count) {
    if (count > 1) return count;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board[r][c] == 0) {
          for (int n = 1; n <= 9; n++) {
            if (_isValid(board, r, c, n)) {
              board[r][c] = n;
              count = _countSolutions(board, count);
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
    final puzzle = _digHoles(board, Difficulty.medium.cluesCount);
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
            if (_isValid(board, r, c, n)) {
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
