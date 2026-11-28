import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/sudoku_puzzle.dart';
import 'sudoku_cell.dart';

/// The 9×9 Sudoku grid with box dividers matching Cinematic Noir design.
class SudokuGrid extends StatelessWidget {
  const SudokuGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    if (game.cells == null) return const SizedBox();
    final palette = game.palette;

    final size = game.gridSize;

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: palette.outlineVariant.withAlpha(40),
          border: Border.all(color: palette.outlineVariant, width: 1.5),
        ),
        child: CustomPaint(
          painter: _GridPainter(
            dividerColor: palette.outlineVariant,
            variant: game.activeVariant,
          ),
          child: ClipRect(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: size,
                mainAxisSpacing: 1,
                crossAxisSpacing: 1,
              ),
              itemCount: size * size,
              itemBuilder: (context, index) {
                final row = index ~/ size;
                final col = index % size;
                return SudokuCellWidget(row: row, col: col);
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws 2px box dividers for the sub-grids and diagonal guide lines.
class _GridPainter extends CustomPainter {
  final Color dividerColor;
  final SudokuVariant variant;

  _GridPainter({required this.dividerColor, required this.variant});

  @override
  void paint(Canvas canvas, Size size) {
    final sizeCount = variant == SudokuVariant.mini ? 4 : 9;
    final boxSize = variant == SudokuVariant.mini ? 2 : 3;

    final paint = Paint()
      ..color = dividerColor
      ..strokeWidth = 2;

    final cellW = size.width / sizeCount;
    final cellH = size.height / sizeCount;

    // Draw thick lines after every sub-grid box divider
    final intervals = sizeCount ~/ boxSize;
    for (int i = 1; i < intervals; i++) {
      final x = cellW * boxSize * i;
      final y = cellH * boxSize * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Paint decorative diagonal guides for the diagonal variant
    if (variant == SudokuVariant.diagonal) {
      final diagPaint = Paint()
        ..color = dividerColor.withAlpha(50)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset.zero, Offset(size.width, size.height), diagPaint);
      canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), diagPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.dividerColor != dividerColor || oldDelegate.variant != variant;
}
