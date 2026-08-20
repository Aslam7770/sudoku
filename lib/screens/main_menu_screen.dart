import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sudoku_puzzle.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 48),
              // ── Header ──────────────────────────────────────────────
              _Header(),
              const SizedBox(height: 60),
              // ── Difficulty Buttons ───────────────────────────────────
              _DifficultyButtons(),
              const SizedBox(height: 40),
              // ── Divider ──────────────────────────────────────────────
              Container(height: 1, color: AppColors.outlineVariant.withAlpha(60)),
              const SizedBox(height: 32),
              // ── Secondary Actions ────────────────────────────────────
              _SecondaryActions(),
              const Spacer(),
              // ── Footer ──────────────────────────────────────────────
              _Footer(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'MINIMAL',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                letterSpacing: 10,
                color: AppColors.primary,
              ),
        ),
        Text(
          'SUDOKU',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                letterSpacing: 10,
                color: AppColors.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _DifficultyButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _DiffBtn(difficulty: Difficulty.easy),
        const SizedBox(height: 12),
        _DiffBtn(difficulty: Difficulty.medium),
        const SizedBox(height: 12),
        _DiffBtn(difficulty: Difficulty.hard),
        const SizedBox(height: 12),
        _DiffBtn(difficulty: Difficulty.expert),
      ],
    );
  }
}

class _DiffBtn extends StatefulWidget {
  final Difficulty difficulty;
  const _DiffBtn({required this.difficulty});

  @override
  State<_DiffBtn> createState() => _DiffBtnState();
}

class _DiffBtnState extends State<_DiffBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isExpert = widget.difficulty == Difficulty.expert;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        _startGame(context);
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: _pressed
              ? AppColors.primary
              : AppColors.cellBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _pressed
                ? AppColors.primary
                : AppColors.outlineVariant.withAlpha(80),
          ),
          boxShadow: _pressed
              ? [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(60),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            widget.difficulty.label,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
              color: _pressed
                  ? AppColors.onPrimary
                  : isExpert
                      ? AppColors.outlineVariant
                      : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  void _startGame(BuildContext context) {
    context.read<GameProvider>().startGame(widget.difficulty);
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, anim, _) => const GameScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 150),
      ),
    );
  }
}

class _SecondaryActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MenuRow(
          icon: Icons.calendar_today_outlined,
          label: 'DAILY CHALLENGE',
          onTap: () {
            context.read<GameProvider>().startDaily();
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (_, anim, _) => const GameScreen(),
                transitionsBuilder: (_, anim, _, child) =>
                    FadeTransition(opacity: anim, child: child),
                transitionDuration: const Duration(milliseconds: 150),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        _MenuRow(
          icon: Icons.bar_chart_rounded,
          label: 'STATISTICS',
          onTap: () => _showStats(context),
        ),
      ],
    );
  }

  void _showStats(BuildContext context) {
    final game = context.read<GameProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'STATISTICS',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    letterSpacing: 4,
                  ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(value: '${game.totalSolved}', label: 'SOLVED'),
                _StatItem(value: '${game.dailyStreak}', label: 'STREAK'),
                _StatItem(
                  value: game.bestTimes[Difficulty.easy] != null
                      ? _fmt(game.bestTimes[Difficulty.easy]!)
                      : '--',
                  label: 'BEST EASY',
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .displayLarge
              ?.copyWith(fontSize: 28, color: AppColors.primary),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            letterSpacing: 1.5,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, color: AppColors.onSurfaceVariant, size: 20),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const Text(
            'CINEMATIC NOIR EDITION',
            style: TextStyle(
              fontSize: 9,
              letterSpacing: 3,
              color: AppColors.outlineVariant,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 80,
            height: 1,
            color: AppColors.outlineVariant.withAlpha(60),
          ),
        ],
      ),
    );
  }
}
