import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sudoku_puzzle.dart';
import '../providers/game_provider.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/number_pad.dart';
import '../widgets/action_bar.dart';
import 'pause_screen.dart';
import 'complete_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    if (game.isGenerating || game.puzzle == null || game.cells == null) {
      return Scaffold(
        backgroundColor: game.palette.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(game.palette.primary),
              ),
              const SizedBox(height: 20),
              Text(
                'INVESTIGATING PUZZLE...',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: game.palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Navigate to complete screen on completion
    if (game.isComplete) {
      WidgetsBinding.instance.addPostFrameCallback((ts) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (context, anim, secondary) => const CompleteScreen(),
              transitionsBuilder: (context, anim, secondary, child) =>
                  FadeTransition(opacity: anim, child: child),
              transitionDuration: const Duration(milliseconds: 200),
            ),
          );
        }
      });
    }

    final palette = game.palette;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldLeave = await _confirmExit(context);
        if (shouldLeave && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: palette.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                // ── Top Bar ──────────────────────────────────────────────
                const _TopBar(),
                const SizedBox(height: 16),
                // ── Grid ────────────────────────────────────────────────
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 450,
                        maxHeight: 450,
                      ),
                      child: const SudokuGrid(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // ── Number Pad ───────────────────────────────────────────
                const NumberPad(),
                const SizedBox(height: 20),
                // ── Action Bar ───────────────────────────────────────────
                const ActionBar(),
                const SizedBox(height: 16),
                const _MockAdBanner(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmExit(BuildContext context) async {
    final game = context.read<GameProvider>();
    final palette = game.palette;
    game.pauseGame();
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: palette.surfaceContainer.withAlpha(220),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: palette.outlineVariant.withAlpha(60)),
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
                color: palette.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 32),
            // Title
            Text(
              'QUIT GAME?',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    letterSpacing: 6,
                    color: palette.onSurface,
                    fontSize: (Theme.of(context).textTheme.headlineMedium?.fontSize ?? 24) * (game.largeFontEnabled ? 1.1 : 1.0),
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'Your current progress will be lost.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: game.largeFontEnabled ? 15 : 13,
                color: palette.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            // Action buttons styled like _PauseButton
            _DialogButton(
              label: 'CONTINUE PLAYING',
              icon: Icons.play_arrow_rounded,
              isPrimary: true,
              onTap: () => Navigator.of(ctx).pop(false),
            ),
            const SizedBox(height: 12),
            _DialogButton(
              label: 'QUIT TO MAIN MENU',
              icon: Icons.exit_to_app_rounded,
              isPrimary: false,
              onTap: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      ),
    );
    if (result != true) game.resumeGame();
    return result ?? false;
  }
}

class _DialogButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  const _DialogButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  State<_DialogButton> createState() => _DialogButtonState();
}

class _DialogButtonState extends State<_DialogButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final palette = game.palette;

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
              ? palette.primary
              : widget.isPrimary
                  ? palette.surfaceContainerHigh
                  : palette.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          boxShadow: widget.isPrimary && !_pressed && game.animationsEnabled
              ? [
                  BoxShadow(
                    color: palette.primary.withAlpha(30),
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
              size: 20 * (game.largeFontEnabled ? 1.15 : 1.0),
              color: _pressed ? palette.onPrimary : palette.onSurface,
            ),
            const SizedBox(width: 10),
            Text(
              widget.label,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: game.largeFontEnabled ? 15 : 13,
                fontWeight: FontWeight.w600,
                letterSpacing: widget.isPrimary ? 4 : 3,
                color: _pressed ? palette.onPrimary : palette.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final palette = game.palette;

    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: palette.onSurfaceVariant,
              size: 20 * (game.largeFontEnabled ? 1.2 : 1.0),
            ),
          ),
          // Difficulty label
          Text(
            game.puzzle?.difficulty.label ?? '',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: game.largeFontEnabled ? 16 : 14,
                  letterSpacing: 4,
                  color: palette.onSurfaceVariant,
                ),
          ),
          // Timer + Pause
          Row(
            children: [
              Icon(Icons.timer_outlined,
                  color: palette.onSurfaceVariant, size: 16 * (game.largeFontEnabled ? 1.2 : 1.0)),
              const SizedBox(width: 4),
              Text(
                game.timerLabel,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: game.largeFontEnabled ? 16 : 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                  color: palette.onSurface,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () {
                  game.pauseGame();
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => ChangeNotifierProvider.value(
                      value: game,
                      child: const PauseScreen(),
                    ),
                  ).then((value) => game.resumeGame());
                },
                child: Container(
                  width: 32 * (game.largeFontEnabled ? 1.2 : 1.0),
                  height: 32 * (game.largeFontEnabled ? 1.2 : 1.0),
                  decoration: BoxDecoration(
                    color: palette.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.pause_rounded,
                    color: palette.onSurface,
                    size: 18 * (game.largeFontEnabled ? 1.15 : 1.0),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MockAdBanner extends StatelessWidget {
  const _MockAdBanner();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final palette = game.palette;

    return Container(
      width: double.infinity,
      height: 50,
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      decoration: BoxDecoration(
        color: palette.cellBackground,
        border: Border.all(color: palette.outlineVariant.withAlpha(50)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(color: palette.outlineVariant, width: 0.8),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'AD',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Try "Noir Chess" — Modern minimalist board game!',
              style: TextStyle(
                fontSize: 9,
                color: palette.onSurfaceVariant,
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
