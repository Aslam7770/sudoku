import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

import 'dart:async';

/// Undo / Erase / Notes toggle action bar.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final isSubscribed = game.isSubscribed;
    final hasHints = game.hintsRemaining > 0 || isSubscribed;

    final hintLabel = isSubscribed
        ? 'HINT ∞'
        : (game.hintsRemaining > 0
            ? 'HINT ${game.hintsRemaining}'
            : 'AD HINT');
    final hintIcon = (game.hintsRemaining > 0 || isSubscribed)
        ? Icons.lightbulb_outline_rounded
        : Icons.video_collection_outlined;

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
          icon: hintIcon,
          label: hintLabel,
          onTap: hasHints
              ? game.useHint
              : () => _showRewardedAd(context, game),
          isActive: false,
          dimmed: false,
        ),
      ],
    );
  }

  void _showRewardedAd(BuildContext context, GameProvider game) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _RewardedAdDialog(game: game),
    );
  }
}

class _RewardedAdDialog extends StatefulWidget {
  final GameProvider game;
  const _RewardedAdDialog({required this.game});

  @override
  State<_RewardedAdDialog> createState() => _RewardedAdDialogState();
}

class _RewardedAdDialogState extends State<_RewardedAdDialog> {
  int _secondsLeft = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          _timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.game.palette;
    final isComplete = _secondsLeft == 0;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 32),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: palette.surfaceContainer.withAlpha(240),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.outlineVariant.withAlpha(80)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isComplete ? 'REWARD EARNED!' : 'SPONSORED AD',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: palette.onSurface,
                    decoration: TextDecoration.none,
                  ),
                ),
                if (!isComplete)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: palette.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${_secondsLeft}s',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: palette.primary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            // Mock Ad Banner Content
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: palette.cellBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.outlineVariant.withAlpha(40)),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.video_library_rounded, color: palette.primary, size: 36),
                    const SizedBox(height: 10),
                    Text(
                      'MINIMAL SUDOKU PRO',
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: palette.primary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upgrade to remove ads and unlock diagonal grids!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9,
                        color: palette.onSurfaceVariant,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (5 - _secondsLeft) / 5,
                backgroundColor: palette.cellBackground,
                valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 28),
            // Close / Claim Button
            GestureDetector(
              onTap: isComplete
                  ? () {
                      Navigator.of(context).pop();
                      widget.game.grantRewardedHint();
                    }
                  : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isComplete ? palette.primary : palette.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    isComplete ? 'CLAIM HINT' : 'WATCHING AD...',
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: isComplete ? palette.onPrimary : palette.outlineVariant,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
    final game = context.watch<GameProvider>();
    final palette = game.palette;

    final color = dimmed
        ? palette.outlineVariant
        : isActive
            ? palette.primary
            : palette.onSurfaceVariant;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48 * (game.largeFontEnabled ? 1.15 : 1.0),
            height: 48 * (game.largeFontEnabled ? 1.15 : 1.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive
                  ? palette.primary
                  : palette.cellBackground,
              boxShadow: isActive && game.animationsEnabled
                  ? [
                      BoxShadow(
                        color: palette.primary.withAlpha(80),
                        blurRadius: 15,
                        spreadRadius: 1,
                      )
                    ]
                  : [],
            ),
            child: Icon(
              icon,
              color: isActive ? palette.onPrimary : color,
              size: 22 * (game.largeFontEnabled ? 1.15 : 1.0),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 9 * (game.largeFontEnabled ? 1.2 : 1.0),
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
