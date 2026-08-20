import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

/// 1×9 number input pad with Cinematic Noir styling and remaining count badges.
class NumberPad extends StatelessWidget {
  const NumberPad({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    if (game.cells == null) return const SizedBox();
    final size = game.gridSize;

    return Row(
      children: List.generate(
        size,
        (i) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _NumButton(number: i + 1),
          ),
        ),
      ),
    );
  }
}

class _NumButton extends StatefulWidget {
  final int number;
  const _NumButton({required this.number});

  @override
  State<_NumButton> createState() => _NumButtonState();
}

class _NumButtonState extends State<_NumButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    if (game.cells == null) return const SizedBox();

    // Highlight the number if it matches selected cell's value
    final selVal = (game.selectedRow != null && game.selectedCol != null)
        ? game.cells![game.selectedRow!][game.selectedCol!].value
        : 0;
    final isActive = selVal == widget.number;

    final remaining = game.remainingCount(widget.number);
    final isComplete = remaining == 0;

    final palette = game.palette;
    final scale = game.largeFontEnabled ? 1.2 : 1.0;

    return GestureDetector(
      onTapDown: isComplete
          ? null
          : (_) {
              _ctrl.forward();
              game.enterNumber(widget.number);
            },
      onTapUp: isComplete ? null : (_) => _ctrl.reverse(),
      onTapCancel: isComplete ? null : () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 52 * scale,
          decoration: BoxDecoration(
            color: isComplete
                ? Colors.transparent
                : isActive
                    ? palette.primary.withAlpha(30)
                    : palette.cellBackground,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isComplete
                  ? Colors.transparent
                  : isActive
                      ? palette.primary.withAlpha(80)
                      : Colors.transparent,
            ),
            boxShadow: isActive && !isComplete && game.animationsEnabled
                ? [
                    BoxShadow(
                      color: palette.primary.withAlpha(40),
                      blurRadius: 10,
                    )
                  ]
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // The digit
              Text(
                '${widget.number}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 22 * (game.largeFontEnabled ? 1.15 : 1.0),
                      color: isComplete
                          ? palette.outlineVariant
                          : isActive
                              ? palette.primary
                              : palette.onSurface,
                    ),
              ),
              const SizedBox(height: 2),
              // Remaining count badge
              Text(
                isComplete ? '✓' : '$remaining',
                style: TextStyle(
                  fontSize: 9 * (game.largeFontEnabled ? 1.2 : 1.0),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                  color: isComplete
                      ? palette.outlineVariant
                      : isActive
                          ? palette.primary.withAlpha(200)
                          : palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
