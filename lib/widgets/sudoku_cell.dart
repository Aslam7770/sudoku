import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

/// A single Sudoku cell widget with Cinematic Noir styling.
class SudokuCellWidget extends StatelessWidget {
  final int row;
  final int col;

  const SudokuCellWidget({super.key, required this.row, required this.col});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    if (game.cells == null) return const SizedBox();
    final cell = game.cells![row][col];
    final isSelected = game.isCellSelected(row, col);
    final isHighlighted = game.isCellHighlighted(row, col);
    final isSameNum = game.isSameNumber(row, col);
    final isError = game.isCellError(row, col);

    final palette = game.palette;

    Color bgColor;
    List<BoxShadow> shadows = [];
    Border? border;

    if (isSelected) {
      bgColor = palette.cellActive;
      shadows = game.animationsEnabled
          ? [
              BoxShadow(
                color: palette.primary.withAlpha(80),
                blurRadius: 15,
                spreadRadius: 1,
              ),
            ]
          : [];
      border = Border.all(color: palette.primary, width: 1.5);
    } else if (isSameNum && cell.value != 0) {
      bgColor = palette.cellSameNumber;
    } else if (isHighlighted) {
      bgColor = palette.cellHighlight;
    } else {
      bgColor = palette.cellBackground;
    }

    if (isError) {
      bgColor = palette.error.withAlpha(30);
    }

    Widget content;
    if (cell.value != 0) {
      content = Text(
        '${cell.value}',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: isError
                  ? palette.error
                  : cell.isGiven
                      ? palette.primary
                      : isSelected
                          ? palette.primary
                          : palette.userEntry,
              fontWeight: cell.isGiven
                  ? FontWeight.w700
                  : FontWeight.w300,
              fontSize: (cell.isGiven ? 22 : 20) * (game.largeFontEnabled ? 1.2 : 1.0),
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
    final game = context.watch<GameProvider>();
    final palette = game.palette;
    final fontSize = (game.largeFontEnabled ? 10.0 : 8.0);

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
                  style: TextStyle(
                    fontSize: fontSize,
                    color: palette.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : const SizedBox.shrink(),
        );
      }),
    );
  }
}
