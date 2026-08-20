import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// Undo / Erase / Notes toggle action bar.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ActionButton(
          icon: Icons.undo_rounded,
          label: game.canUndo
              ? 'UNDO ${game.undoCount}'
              : 'UNDO',
          onTap: game.canUndo ? game.undo : null,
          dimmed: !game.canUndo,
        ),
        const SizedBox(width: 32),
        _ActionButton(
          icon: Icons.auto_fix_high_rounded,
          label: 'ERASE',
          onTap: game.eraseCell,
        ),
        const SizedBox(width: 32),
        _ActionButton(
          icon: Icons.edit_note_rounded,
          label: game.notesMode ? 'NOTES ON' : 'NOTES',
          onTap: game.toggleNotesMode,
          isActive: game.notesMode,
        ),
        const SizedBox(width: 32),
        _ActionButton(
          icon: Icons.lightbulb_outline_rounded,
          label: 'HINT ${game.hintsRemaining}',
          onTap: game.hintsRemaining > 0 ? game.useHint : null,
          isActive: false,
          dimmed: game.hintsRemaining == 0,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isActive;
  final bool dimmed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = dimmed
        ? AppColors.outlineVariant
        : isActive
            ? AppColors.primary
            : AppColors.onSurfaceVariant;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? AppColors.primary
                  : AppColors.cellBackground,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(80),
                        blurRadius: 15,
                        spreadRadius: 1,
                      )
                    ]
                  : [],
            ),
            child: Icon(
              icon,
              color: isActive ? AppColors.onPrimary : color,
              size: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
