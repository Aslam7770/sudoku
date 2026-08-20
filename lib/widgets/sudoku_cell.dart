import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// A single Sudoku cell widget with Cinematic Noir styling.
class SudokuCellWidget extends StatelessWidget {
  final int row;
  final int col;

  const SudokuCellWidget({super.key, required this.row, required this.col});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final cell = game.cells![row][col];
    final isSelected = game.isCellSelected(row, col);
    final isHighlighted = game.isCellHighlighted(row, col);
    final isSameNum = game.isSameNumber(row, col);
    final isError = game.isCellError(row, col);

    Color bgColor;
    List<BoxShadow> shadows = [];
    Border? border;

    if (isSelected) {
      bgColor = AppColors.cellActive;
      shadows = [
        const BoxShadow(
          color: Color(0x4DFFFFFF),
          blurRadius: 15,
          spreadRadius: 1,
        ),
      ];
      border = Border.all(color: AppColors.primary, width: 1);
    } else if (isSameNum && cell.value != 0) {
      bgColor = const Color(0xFF1E1E1E);
    } else if (isHighlighted) {
      bgColor = const Color(0xFF1A1A1A);
    } else {
      bgColor = AppColors.cellBackground;
    }

    if (isError) {
      bgColor = const Color(0xFF2A1010);
    }

    Widget content;
    if (cell.value != 0) {
      content = Text(
        '${cell.value}',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: isError
                  ? const Color(0xFFFF6B6B)
                  : cell.isGiven
                      ? AppColors.primary           // Given: pure white
                      : isSelected
                          ? AppColors.primary
                          : const Color(0xFF8A9BB0), // User: muted blue-grey
              fontWeight: cell.isGiven
                  ? FontWeight.w700  // Given: bold — clearly pre-filled
                  : FontWeight.w300, // User: thin — clearly your input
              fontSize: cell.isGiven ? 22 : 20,
            ),
      );
    } else if (cell.notes.isNotEmpty) {
      content = _NotesGrid(notes: cell.notes);
    } else {
      content = const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () => game.selectCell(row, col),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: bgColor,
          border: border,
          boxShadow: shadows,
        ),
        child: Center(child: content),
      ),
    );
  }
}

class _NotesGrid extends StatelessWidget {
  final Set<int> notes;
  const _NotesGrid({required this.notes});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(1),
      children: List.generate(9, (i) {
        final n = i + 1;
        return Center(
          child: notes.contains(n)
              ? Text(
                  '$n',
                  style: const TextStyle(
                    fontSize: 8,
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : const SizedBox.shrink(),
        );
      }),
    );
  }
}
