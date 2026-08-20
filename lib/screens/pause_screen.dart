import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// Glassmorphic pause overlay — shown as a bottom sheet over the game.
class PauseScreen extends StatelessWidget {
  const PauseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withAlpha(220),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppColors.outlineVariant.withAlpha(60)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.outlineVariant,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 32),
          // Title
          Text(
            'PAUSED',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  letterSpacing: 6,
                ),
          ),
          const SizedBox(height: 40),
          // Resume button
          _PauseButton(
            label: 'RESUME',
            icon: Icons.play_arrow_rounded,
            isPrimary: true,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 12),
          _PauseButton(
            label: 'RESTART',
            icon: Icons.refresh_rounded,
            isPrimary: false,
            onTap: () {
              game.startGame(game.puzzle!.difficulty);
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 24),
          Container(height: 1, color: AppColors.outlineVariant.withAlpha(60)),
          const SizedBox(height: 24),
          // Toggles
          _ToggleRow(
            icon: Icons.volume_up_rounded,
            label: 'SOUND',
            value: game.soundEnabled,
            onChanged: (_) => game.toggleSound(),
          ),
          const SizedBox(height: 20),
          _ToggleRow(
            icon: Icons.vibration_rounded,
            label: 'HAPTICS',
            value: game.hapticsEnabled,
            onChanged: (_) => game.toggleHaptics(),
          ),
          const SizedBox(height: 28),
          // Quit to menu
          GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.exit_to_app_rounded,
                    color: AppColors.onSurfaceVariant, size: 16),
                const SizedBox(width: 8),
                const Text(
                  'QUIT TO MENU',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PauseButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  const _PauseButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  State<_PauseButton> createState() => _PauseButtonState();
}

class _PauseButtonState extends State<_PauseButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _pressed
              ? AppColors.primary
              : widget.isPrimary
                  ? AppColors.surfaceContainerHigh
                  : AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          boxShadow: widget.isPrimary && !_pressed
              ? [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(30),
                    blurRadius: 20,
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.icon,
              size: 20,
              color: _pressed ? AppColors.onPrimary : AppColors.onSurface,
            ),
            const SizedBox(width: 10),
            Text(
              widget.label,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: widget.isPrimary ? 4 : 3,
                color: _pressed ? AppColors.onPrimary : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.onSurfaceVariant, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: AppColors.onSurface,
            ),
          ),
        ),
        _NoirSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _NoirSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NoirSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 26,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: value
              ? AppColors.primary.withAlpha(40)
              : AppColors.surfaceContainerHighest,
          border: Border.all(
            color: value
                ? AppColors.primary.withAlpha(100)
                : AppColors.outlineVariant,
          ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment:
              value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.all(3),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? AppColors.primary : AppColors.onSurfaceVariant,
              boxShadow: value
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(120),
                        blurRadius: 10,
                      ),
                    ]
                  : [],
            ),
          ),
        ),
      ),
    );
  }
}
