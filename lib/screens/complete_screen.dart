import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/sudoku_puzzle.dart';
import '../theme/app_theme.dart';
import 'main_menu_screen.dart';
import 'game_screen.dart';

class CompleteScreen extends StatefulWidget {
  const CompleteScreen({super.key});

  @override
  State<CompleteScreen> createState() => _CompleteScreenState();
}

class _CompleteScreenState extends State<CompleteScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeIn;
  late Animation<double> _scaleIn;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeIn = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.6)),
    );
    _scaleIn = Tween(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: ScaleTransition(
            scale: _scaleIn,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  // ── Title ───────────────────────────────────────────
                  _glowText(context, 'PUZZLE'),
                  _glowText(context, 'COMPLETE!'),
                  const SizedBox(height: 12),
                  const Text(
                    'GREAT JOB!',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 4,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 48),
                  // ── Time Stats ──────────────────────────────────────
                  _TimeRow(
                    label: 'TIME',
                    value: game.timerLabel,
                    isLarge: true,
                  ),
                  const SizedBox(height: 12),
                  if (game.puzzle != null &&
                      game.bestTimes[game.puzzle!.difficulty] != null)
                    _TimeRow(
                      label: 'BEST TIME',
                      value: _fmt(
                          game.bestTimes[game.puzzle!.difficulty]!),
                      isLarge: false,
                    ),
                  const SizedBox(height: 48),
                  // ── Achievements ─────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (game.isNewRecord)
                        _Achievement(
                          icon: Icons.star_rounded,
                          label: 'NEW\nRECORD!',
                          active: true,
                        ),
                      _Achievement(
                        icon: Icons.calendar_today_rounded,
                        label: 'DAILY\nSTREAK +1',
                        active: true,
                      ),
                      _Achievement(
                        icon: Icons.emoji_events_rounded,
                        label: '${game.totalSolved}\nSOLVED!',
                        active: false,
                      ),
                    ],
                  ),
                  const Spacer(flex: 2),
                  Container(
                    height: 1,
                    color: AppColors.outlineVariant.withAlpha(60),
                  ),
                  const SizedBox(height: 24),
                  // ── Buttons ──────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _CompleteButton(
                          label: 'HOME',
                          isPrimary: false,
                          onTap: () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                  builder: (_) => const MainMenuScreen()),
                              (r) => false,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CompleteButton(
                          label: 'NEXT PUZZLE',
                          isPrimary: true,
                          onTap: () {
                            game.startGame(
                                game.puzzle?.difficulty ?? Difficulty.easy);
                            Navigator.of(context).pushReplacement(
                              PageRouteBuilder(
                                pageBuilder: (_, anim, _) =>
                                    const GameScreen(),
                                transitionsBuilder: (_, anim, _, child) =>
                                    FadeTransition(
                                        opacity: anim, child: child),
                                transitionDuration:
                                    const Duration(milliseconds: 150),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _glowText(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: 32,
            letterSpacing: 6,
            color: AppColors.primary,
            shadows: [
              Shadow(
                color: AppColors.primary.withAlpha(120),
                blurRadius: 20,
              ),
            ],
          ),
    );
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }
}

class _TimeRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLarge;

  const _TimeRow({
    required this.label,
    required this.value,
    required this.isLarge,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '$label:  ',
          style: const TextStyle(
            fontSize: 10,
            letterSpacing: 3,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: isLarge ? 36 : 22,
            fontWeight: FontWeight.w500,
            letterSpacing: 3,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _Achievement extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const _Achievement({
    required this.icon,
    required this.label,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
                ? AppColors.surfaceContainerHigh
                : AppColors.cellBackground,
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(60),
                      blurRadius: 15,
                    ),
                  ]
                : [],
          ),
          child: Icon(
            icon,
            color: active ? AppColors.primary : AppColors.onSurfaceVariant,
            size: 26,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9,
            letterSpacing: 1.5,
            height: 1.6,
            color:
                active ? AppColors.onSurface : AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CompleteButton extends StatefulWidget {
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  const _CompleteButton({
    required this.label,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  State<_CompleteButton> createState() => _CompleteButtonState();
}

class _CompleteButtonState extends State<_CompleteButton> {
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
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _pressed
              ? AppColors.primary
              : widget.isPrimary
                  ? AppColors.surfaceContainerHigh
                  : AppColors.cellBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isPrimary && !_pressed
                ? AppColors.primary.withAlpha(60)
                : Colors.transparent,
          ),
          boxShadow: widget.isPrimary && !_pressed
              ? [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(40),
                    blurRadius: 20,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: _pressed ? AppColors.onPrimary : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
