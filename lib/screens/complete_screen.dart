import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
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

class _CompleteCompleteParticle {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  double alpha;
  final Color color;

  _CompleteCompleteParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.alpha,
    required this.color,
  });

  void update() {
    x += vx;
    y += vy;
    vy += 0.15; // Gravity
    alpha = (alpha - 0.02).clamp(0.0, 1.0);
  }
}

class _CompleteScreenState extends State<CompleteScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeIn;
  late Animation<double> _scaleIn;
  late Ticker _ticker;
  final List<_CompleteCompleteParticle> _particles = [];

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

    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      setState(() {
        for (final p in _particles) {
          p.update();
        }
        _particles.removeWhere((p) => p.alpha <= 0);
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final game = context.read<GameProvider>();
        if (game.animationsEnabled) {
          _spawnParticles(MediaQuery.of(context).size);
          _ticker.start();
        }
      }
    });
  }

  void _spawnParticles(Size screenSize) {
    final rand = math.Random();
    final game = context.read<GameProvider>();
    final palette = game.palette;
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height / 3;

    final particleColors = [
      palette.primary,
      palette.userEntry,
      palette.onSurfaceVariant,
    ];

    for (int i = 0; i < 35; i++) {
      final angle = rand.nextDouble() * 2 * math.pi;
      final speed = rand.nextDouble() * 4 + 2;
      _particles.add(
        _CompleteCompleteParticle(
          x: centerX,
          y: centerY,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed - 3.0,
          size: rand.nextDouble() * 5 + 3,
          alpha: 1.0,
          color: particleColors[rand.nextInt(particleColors.length)],
        ),
      );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final palette = game.palette;
    final scale = game.largeFontEnabled ? 1.15 : 1.0;
    final isFailure = game.timedOut;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Particle layer
            if (!isFailure && game.animationsEnabled && _particles.isNotEmpty)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _ParticlePainter(particles: _particles),
                  ),
                ),
              ),
            FadeTransition(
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
                      if (isFailure) ...[
                        _glowText(context, 'CHALLENGE', palette, game.animationsEnabled),
                        _glowText(context, 'FAILED', palette, game.animationsEnabled),
                      ] else ...[
                        _glowText(context, 'PUZZLE', palette, game.animationsEnabled),
                        _glowText(context, 'COMPLETE!', palette, game.animationsEnabled),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        isFailure ? 'TIME EXPIRED!' : 'GREAT JOB!',
                        style: TextStyle(
                          fontSize: 11 * scale,
                          letterSpacing: 4,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 48),
                      // ── Time Stats ──────────────────────────────────────
                      _TimeRow(
                        label: isFailure ? 'STATUS' : 'TIME',
                        value: isFailure ? '00:00' : game.timerLabel,
                        isLarge: true,
                      ),
                      const SizedBox(height: 12),
                      if (!isFailure && game.puzzle != null &&
                          game.bestTimes[game.puzzle!.difficulty] != null)
                        _TimeRow(
                          label: 'BEST TIME',
                          value: _fmt(
                              game.bestTimes[game.puzzle!.difficulty]!),
                          isLarge: false,
                        ),
                      const SizedBox(height: 48),
                      // ── Achievements / Fail Message ──────────────────────
                      if (isFailure)
                        Text(
                          'TRY AGAIN TO BEAT THE CLOCK AND UNLOCK ACHIEVEMENT BADGES.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10 * scale,
                            color: palette.onSurfaceVariant,
                            letterSpacing: 1.2,
                            height: 1.5,
                          ),
                        )
                      else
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
                        color: palette.outlineVariant.withAlpha(60),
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
                              label: isFailure ? 'RETRY' : 'NEXT PUZZLE',
                              isPrimary: true,
                              onTap: () {
                                game.startGame(
                                  game.puzzle?.difficulty ?? Difficulty.easy,
                                  variant: game.activeVariant,
                                  challengeMode: game.activeChallengeMode,
                                );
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
          ],
        ),
      ),
    );
  }

  Widget _glowText(BuildContext context, String text, ThemePalette palette, bool animationEnabled) {
    final game = context.watch<GameProvider>();
    final scale = game.largeFontEnabled ? 1.15 : 1.0;

    return Text(
      text,
      style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: 32 * scale,
            letterSpacing: 6,
            color: palette.primary,
            shadows: animationEnabled
                ? [
                    Shadow(
                      color: palette.primary.withAlpha(120),
                      blurRadius: 20,
                    ),
                  ]
                : [],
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
    final game = context.watch<GameProvider>();
    final palette = game.palette;
    final scale = game.largeFontEnabled ? 1.15 : 1.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '$label:  ',
          style: TextStyle(
            fontSize: 10 * scale,
            letterSpacing: 3,
            color: palette.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: (isLarge ? 36.0 : 22.0) * scale,
            fontWeight: FontWeight.w500,
            letterSpacing: 3,
            color: palette.primary,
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
    final game = context.watch<GameProvider>();
    final palette = game.palette;
    final scale = game.largeFontEnabled ? 1.15 : 1.0;

    return Column(
      children: [
        Container(
          width: 52 * scale,
          height: 52 * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
                ? palette.surfaceContainerHigh
                : palette.cellBackground,
            boxShadow: active && game.animationsEnabled
                ? [
                    BoxShadow(
                      color: palette.primary.withAlpha(60),
                      blurRadius: 15,
                    ),
                  ]
                : [],
          ),
          child: Icon(
            icon,
            color: active ? palette.primary : palette.onSurfaceVariant,
            size: 26 * scale,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9 * scale,
            letterSpacing: 1.5,
            height: 1.6,
            color:
                active ? palette.onSurface : palette.onSurfaceVariant,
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
    final game = context.watch<GameProvider>();
    final palette = game.palette;
    final scale = game.largeFontEnabled ? 1.15 : 1.0;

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
              ? palette.primary
              : widget.isPrimary
                  ? palette.surfaceContainerHigh
                  : palette.cellBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isPrimary && !_pressed
                ? palette.primary.withAlpha(60)
                : Colors.transparent,
          ),
          boxShadow: widget.isPrimary && !_pressed && game.animationsEnabled
              ? [
                  BoxShadow(
                    color: palette.primary.withAlpha(40),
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
              fontSize: 11 * scale,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: _pressed ? palette.onPrimary : palette.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_CompleteCompleteParticle> particles;

  _ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final paint = Paint()
        ..color = p.color.withAlpha((p.alpha * 255).toInt())
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(p.x, p.y), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
