import 'dart:developer' as developer;
import '../models/sudoku_puzzle.dart';

class AnalyticsService {
  void logPuzzleStart(Difficulty difficulty, SudokuVariant variant, ChallengeMode mode) {
    developer.log(
      'ANALYTICS: puzzle_start - Difficulty: ${difficulty.name}, Variant: ${variant.name}, ChallengeMode: ${mode.name}',
      name: 'Analytics',
    );
  }

  void logPuzzleComplete(Difficulty difficulty, int elapsedSeconds, int hintsUsed, int mistakes) {
    developer.log(
      'ANALYTICS: puzzle_complete - Difficulty: ${difficulty.name}, ElapsedSeconds: $elapsedSeconds, HintsUsed: $hintsUsed, Mistakes: $mistakes',
      name: 'Analytics',
    );
  }

  void logHintUsed(int remaining) {
    developer.log(
      'ANALYTICS: hint_used - Remaining Hints: $remaining',
      name: 'Analytics',
    );
  }

  void logPuzzleAbandoned(Difficulty difficulty, int elapsedSeconds, int completionProgressPercentage) {
    developer.log(
      'ANALYTICS: puzzle_abandoned - Difficulty: ${difficulty.name}, TimeSpent: ${elapsedSeconds}s, CompletionProgress: $completionProgressPercentage%',
      name: 'Analytics',
    );
  }
}
