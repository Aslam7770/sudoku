import '../models/sudoku_puzzle.dart';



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

class SudokuGame {
  SudokuPuzzle? puzzle;
  List<List<SudokuCell>> cells = [];
  int? selectedRow;
  int? selectedCol;
  bool notesMode = false;
  int elapsedSeconds = 0;
  bool isPaused = false;
  bool isComplete = false;
  int hintsRemaining = 3;
  int mistakes = 0;
  int notesUsedInGame = 0;
  bool timedOut = false;
  int timedSecondsRemaining = 0;
  final List<GameMove> undoStack = [];
  final int maxUndoSteps = 20;

  int get gridSize => puzzle?.variant == SudokuVariant.mini ? 4 : 9;

  void init(SudokuPuzzle newPuzzle, {required int initialHints}) {
    puzzle = newPuzzle;
    cells = newPuzzle.cells
        .map((row) => row.map((c) => SudokuCell(
              value: c.value,
              isGiven: c.isGiven,
            )).toList())
        .toList();
    selectedRow = null;
    selectedCol = null;
    notesMode = false;
    undoStack.clear();
    elapsedSeconds = 0;
    isPaused = false;
    isComplete = false;
    hintsRemaining = initialHints;
    mistakes = 0;
    notesUsedInGame = 0;
    timedOut = false;
    
    if (newPuzzle.challengeMode == ChallengeMode.timed) {
      timedSecondsRemaining = newPuzzle.variant == SudokuVariant.mini ? 300 : 900;
    } else {
      timedSecondsRemaining = 0;
    }
  }

  void selectCell(int row, int col) {
    selectedRow = row;
    selectedCol = col;
  }

  bool isCellSelected(int row, int col) =>
      selectedRow == row && selectedCol == col;

  bool isCellHighlighted(int row, int col) {
    if (selectedRow == null || selectedCol == null) return false;
    final boxSize = gridSize == 4 ? 2 : 3;
    return row == selectedRow ||
        col == selectedCol ||
        (row ~/ boxSize == selectedRow! ~/ boxSize && col ~/ boxSize == selectedCol! ~/ boxSize);
  }

  bool isSameNumber(int row, int col) {
    if (selectedRow == null || selectedCol == null) return false;
    final selVal = cells[selectedRow!][selectedCol!].value;
    return selVal != 0 && cells[row][col].value == selVal;
  }

  bool isCellError(int row, int col) {
    if (puzzle == null) return false;
    final cell = cells[row][col];
    if (cell.value == 0 || cell.isGiven) return false;
    return cell.value != puzzle!.solution[row][col];
  }

  void toggleNotesMode() {
    notesMode = !notesMode;
  }

  // Returns sound play action if successful
  String? enterNumber(int num) {
    if (selectedRow == null || selectedCol == null) return null;
    if (num < 1 || num > gridSize) return null;
    final cell = cells[selectedRow!][selectedCol!];
    if (cell.isGiven) return null;

    undoStack.add(GameMove(
      row: selectedRow!,
      col: selectedCol!,
      previousValue: cell.value,
      previousNotes: Set.from(cell.notes),
    ));
    if (undoStack.length > maxUndoSteps) undoStack.removeAt(0);

    if (notesMode) {
      final newNotes = Set<int>.from(cell.notes);
      if (newNotes.contains(num)) {
        newNotes.remove(num);
      } else {
        newNotes.add(num);
        notesUsedInGame++;
      }
      cells[selectedRow!][selectedCol!] =
          cell.copyWith(value: 0, notes: newNotes);
      return 'tap';
    } else {
      cells[selectedRow!][selectedCol!] =
          cell.copyWith(value: num, notes: {});
      // Check for mistake
      if (num != puzzle!.solution[selectedRow!][selectedCol!]) {
        mistakes++;
        return 'error';
      } else {
        return 'correct';
      }
    }
  }

  bool eraseCell() {
    if (selectedRow == null || selectedCol == null) return false;
    final cell = cells[selectedRow!][selectedCol!];
    if (cell.isGiven || (cell.value == 0 && cell.notes.isEmpty)) return false;

    undoStack.add(GameMove(
      row: selectedRow!,
      col: selectedCol!,
      previousValue: cell.value,
      previousNotes: Set.from(cell.notes),
    ));
    if (undoStack.length > maxUndoSteps) undoStack.removeAt(0);
    cells[selectedRow!][selectedCol!] =
        cell.copyWith(value: 0, notes: {});
    return true;
  }

  bool undo() {
    if (undoStack.isEmpty) return false;
    final move = undoStack.removeLast();
    cells[move.row][move.col] = SudokuCell(
      value: move.previousValue,
      isGiven: cells[move.row][move.col].isGiven,
      notes: move.previousNotes,
    );
    return true;
  }
}
