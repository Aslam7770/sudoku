import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'sudoku_cell.dart';

/// The 9×9 Sudoku grid with box dividers matching Cinematic Noir design.
class SudokuGrid extends StatelessWidget {
  const SudokuGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cellBorderBox,
          border: Border.all(color: const Color(0xFF555555), width: 1.5),
        ),
        child: CustomPaint(
          painter: _GridPainter(),
          child: ClipRect(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 9,
                mainAxisSpacing: 1,
                crossAxisSpacing: 1,
              ),
              itemCount: 81,
              itemBuilder: (context, index) {
                final row = index ~/ 9;
                final col = index % 9;
                return SudokuCellWidget(row: row, col: col);
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws 2px box dividers for the 3×3 sub-grids.
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF555555)
      ..strokeWidth = 2;

    final cellW = size.width / 9;
    final cellH = size.height / 9;

    // Draw thick lines after every 3rd column/row
    for (int i = 1; i <= 2; i++) {
      final x = cellW * 3 * i;
      final y = cellH * 3 * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
