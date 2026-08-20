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
    final game = context.watch<GameProvider>();
    final palette = game.palette;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 48),
              // ── Header ──────────────────────────────────────────────
              const _Header(),
              const SizedBox(height: 50),
              // ── Difficulty Buttons ───────────────────────────────────
              const _DifficultyButtons(),
              const SizedBox(height: 32),
              // ── Divider ──────────────────────────────────────────────
              Container(height: 1, color: palette.outlineVariant.withAlpha(60)),
              const SizedBox(height: 24),
              // ── Secondary Actions ────────────────────────────────────
              const _SecondaryActions(),
              const Spacer(),
              // ── Footer ──────────────────────────────────────────────
              const _Footer(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final palette = game.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'MINIMAL',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: game.largeFontEnabled ? 40 : 36,
                fontWeight: FontWeight.w700,
                letterSpacing: 10,
                color: palette.primary,
              ),
        ),
        Text(
          'SUDOKU',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: game.largeFontEnabled ? 40 : 36,
                fontWeight: FontWeight.w700,
                letterSpacing: 10,
                color: palette.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _DifficultyButtons extends StatelessWidget {
  const _DifficultyButtons();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _DiffBtn(difficulty: Difficulty.easy),
        SizedBox(height: 12),
        _DiffBtn(difficulty: Difficulty.medium),
        SizedBox(height: 12),
        _DiffBtn(difficulty: Difficulty.hard),
        SizedBox(height: 12),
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
    final game = context.watch<GameProvider>();
    final palette = game.palette;
    final isExpert = widget.difficulty == Difficulty.expert;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        _showGameSetupSheet(context, widget.difficulty);
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _pressed
              ? palette.primary
              : palette.cellBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _pressed
                ? palette.primary
                : palette.outlineVariant.withAlpha(80),
          ),
          boxShadow: _pressed && game.animationsEnabled
              ? [
                  BoxShadow(
                    color: palette.primary.withAlpha(60),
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
              fontSize: game.largeFontEnabled ? 15 : 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
              color: _pressed
                  ? palette.onPrimary
                  : isExpert
                      ? palette.outlineVariant
                      : palette.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  void _showGameSetupSheet(BuildContext context, Difficulty difficulty) {
    final game = context.read<GameProvider>();
    final palette = game.palette;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final gameLocal = context.watch<GameProvider>();
          final paletteLocal = gameLocal.palette;

          // Local selection state inside the modal
          final isDiagonalUnlocked = gameLocal.totalSolved >= 2;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              MediaQuery.of(context).viewInsets.bottom + 32,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 3,
                    decoration: BoxDecoration(
                      color: paletteLocal.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    'PUZZLE SETUP',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          letterSpacing: 4,
                          color: paletteLocal.onSurface,
                        ),
                  ),
                ),
                const SizedBox(height: 24),

                // Variant selector
                Text(
                  'SELECT BOARD VARIANT',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: paletteLocal.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _setupOptionCard(
                      label: 'STANDARD 9x9',
                      icon: Icons.grid_on_rounded,
                      isActive: gameLocal.activeVariant == SudokuVariant.standard,
                      onTap: () {
                        gameLocal.startGame(difficulty, variant: SudokuVariant.standard, challengeMode: gameLocal.activeChallengeMode);
                        setModalState(() {});
                      },
                      palette: paletteLocal,
                      enabled: true,
                    ),
                    const SizedBox(width: 8),
                    _setupOptionCard(
                      label: 'MINI 4x4',
                      icon: Icons.grid_view_rounded,
                      isActive: gameLocal.activeVariant == SudokuVariant.mini,
                      onTap: () {
                        gameLocal.startGame(difficulty, variant: SudokuVariant.mini, challengeMode: gameLocal.activeChallengeMode);
                        setModalState(() {});
                      },
                      palette: paletteLocal,
                      enabled: true,
                    ),
                    const SizedBox(width: 8),
                    _setupOptionCard(
                      label: 'DIAGONAL 9x9',
                      icon: Icons.explore_rounded,
                      isActive: gameLocal.activeVariant == SudokuVariant.diagonal,
                      onTap: () {
                        if (isDiagonalUnlocked || gameLocal.isSubscribed) {
                          gameLocal.startGame(difficulty, variant: SudokuVariant.diagonal, challengeMode: gameLocal.activeChallengeMode);
                          setModalState(() {});
                        } else {
                          _showMockCheckoutSheet(
                            context: context,
                            title: 'INSPECTOR SUBSCRIPTION',
                            description: 'Solve 2 puzzles to unlock, or subscribe to the Inspector Tier to unlock Diagonal mode instantly, enjoy infinite hints, and remove all ads!',
                            price: '\$1.99/mo',
                            onPurchase: () {
                              gameLocal.purchaseSubscription();
                              setModalState(() {});
                            },
                            palette: paletteLocal,
                          );
                        }
                      },
                      palette: paletteLocal,
                      enabled: isDiagonalUnlocked || gameLocal.isSubscribed,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Challenge mode selector
                Text(
                  'SELECT CHALLENGE MODE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: paletteLocal.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _setupOptionCard(
                      label: 'STANDARD',
                      icon: Icons.play_arrow_rounded,
                      isActive: gameLocal.activeChallengeMode == ChallengeMode.standard,
                      onTap: () {
                        gameLocal.startGame(difficulty, variant: gameLocal.activeVariant, challengeMode: ChallengeMode.standard);
                        setModalState(() {});
                      },
                      palette: paletteLocal,
                      enabled: true,
                    ),
                    const SizedBox(width: 8),
                    _setupOptionCard(
                      label: 'TIMED',
                      icon: Icons.timer_outlined,
                      isActive: gameLocal.activeChallengeMode == ChallengeMode.timed,
                      onTap: () {
                        gameLocal.startGame(difficulty, variant: gameLocal.activeVariant, challengeMode: ChallengeMode.timed);
                        setModalState(() {});
                      },
                      palette: paletteLocal,
                      enabled: true,
                    ),
                    const SizedBox(width: 8),
                    _setupOptionCard(
                      label: 'NO HINTS',
                      icon: Icons.lightbulb_outline_rounded,
                      isActive: gameLocal.activeChallengeMode == ChallengeMode.noHints,
                      onTap: () {
                        gameLocal.startGame(difficulty, variant: gameLocal.activeVariant, challengeMode: ChallengeMode.noHints);
                        setModalState(() {});
                      },
                      palette: paletteLocal,
                      enabled: true,
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Start button
                GestureDetector(
                  onTap: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (_, anim, _) => const GameScreen(),
                        transitionsBuilder: (_, anim, _, child) =>
                            FadeTransition(opacity: anim, child: child),
                        transitionDuration: const Duration(milliseconds: 150),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: paletteLocal.primary,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: gameLocal.animationsEnabled
                          ? [
                              BoxShadow(
                                color: paletteLocal.primary.withAlpha(50),
                                blurRadius: 15,
                              )
                            ]
                          : [],
                    ),
                    child: Center(
                      child: Text(
                        'START GAME',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                          color: paletteLocal.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _setupOptionCard({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
    required ThemePalette palette,
    required bool enabled,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive
                ? palette.primary.withAlpha(20)
                : palette.cellBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isActive
                  ? palette.primary
                  : palette.outlineVariant.withAlpha(60),
              width: isActive ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: enabled
                    ? (isActive ? palette.primary : palette.onSurfaceVariant)
                    : palette.outlineVariant,
                size: 20,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: enabled
                      ? (isActive ? palette.primary : palette.onSurfaceVariant)
                      : palette.outlineVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecondaryActions extends StatelessWidget {
  const _SecondaryActions();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _MenuCard(
          icon: Icons.calendar_today_outlined,
          label: 'DAILY CHALLENGE',
          description: 'Seeded date challenge',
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
        _MenuCard(
          icon: Icons.bar_chart_rounded,
          label: 'STATISTICS',
          description: 'Best difficulty times',
          onTap: () => _showStats(context),
        ),
        _MenuCard(
          icon: Icons.emoji_events_outlined,
          label: 'ACHIEVEMENTS',
          description: 'Badges & leaderboards',
          onTap: () => _showAchievementsAndLeaderboard(context),
        ),
        _MenuCard(
          icon: Icons.settings_outlined,
          label: 'SETTINGS',
          description: 'Themes & customization',
          onTap: () => _showSettings(context),
        ),
      ],
    );
  }

  void _showStats(BuildContext context) {
    final game = context.read<GameProvider>();
    final palette = game.palette;

    showModalBottomSheet(
      context: context,
      backgroundColor: palette.surfaceContainer,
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
                color: palette.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'STATISTICS',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    letterSpacing: 4,
                    color: palette.onSurface,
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

  void _showAchievementsAndLeaderboard(BuildContext context) {
    final game = context.read<GameProvider>();
    final palette = game.palette;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DefaultTabController(
        length: 2,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 3,
                decoration: BoxDecoration(
                  color: palette.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              TabBar(
                labelColor: palette.primary,
                unselectedLabelColor: palette.onSurfaceVariant,
                indicatorColor: palette.primary,
                dividerColor: Colors.transparent,
                labelStyle: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
                tabs: const [
                  Tab(text: 'ACHIEVEMENTS'),
                  Tab(text: 'DAILY RANKINGS'),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 300,
                child: TabBarView(
                  children: [
                    // Achievements Tab
                    _AchievementsView(game: game, palette: palette),
                    // Leaderboards Tab
                    _LeaderboardsView(game: game, palette: palette),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettings(BuildContext context) {
    final game = context.read<GameProvider>();
    final palette = game.palette;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final gameLocal = context.watch<GameProvider>();
          final paletteLocal = gameLocal.palette;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              MediaQuery.of(context).viewInsets.bottom + 32,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 3,
                    decoration: BoxDecoration(
                      color: paletteLocal.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    'SETTINGS & THEMES',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          letterSpacing: 4,
                          color: paletteLocal.onSurface,
                        ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'UNLOCKED PALETTES',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: paletteLocal.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                // Themes row list
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: GameTheme.values.map((t) {
                    final isUnlocked = gameLocal.isThemeUnlocked(t);
                    final isActive = gameLocal.activeTheme == t && !gameLocal.highContrastEnabled;
                    
                    Color previewBg = Colors.grey;
                    Color previewPrimary = Colors.white;
                    switch (t) {
                      case GameTheme.classicNoir:
                        previewBg = ThemePalette.classic.background;
                        previewPrimary = ThemePalette.classic.primary;
                        break;
                      case GameTheme.sepiaNoir:
                        previewBg = ThemePalette.sepia.background;
                        previewPrimary = ThemePalette.sepia.primary;
                        break;
                      case GameTheme.neonNoir:
                        previewBg = ThemePalette.neon.background;
                        previewPrimary = ThemePalette.neon.primary;
                        break;
                      case GameTheme.gradientNoir:
                        previewBg = ThemePalette.gradient.background;
                        previewPrimary = ThemePalette.gradient.primary;
                        break;
                    }

                    return GestureDetector(
                      onTap: () {
                        if (isUnlocked) {
                          gameLocal.selectTheme(t);
                          setModalState(() {});
                        } else {
                          String text = '';
                          if (t == GameTheme.sepiaNoir) text = 'Solve 1 puzzle to unlock Sepia';
                          if (t == GameTheme.neonNoir) text = 'Solve 3 puzzles to unlock Neon';
                          if (t == GameTheme.gradientNoir) text = 'Solve 5 puzzles to unlock Gradient';
                          _showMockCheckoutSheet(
                            context: context,
                            title: 'PREMIUM THEME PACK',
                            description: '$text. Unlock the Premium Bundle today to get instant access to Sepia, Neon, and Gradient themes immediately!',
                            price: '\$0.99',
                            onPurchase: () {
                              gameLocal.purchasePremium();
                              setModalState(() {});
                            },
                            palette: paletteLocal,
                          );
                        }
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: previewBg,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isActive
                                    ? previewPrimary
                                    : paletteLocal.outlineVariant.withAlpha(80),
                                width: isActive ? 2.5 : 1,
                              ),
                              boxShadow: isActive && gameLocal.animationsEnabled
                                  ? [
                                      BoxShadow(
                                        color: previewPrimary.withAlpha(60),
                                        blurRadius: 8,
                                      )
                                    ]
                                  : [],
                            ),
                            child: Icon(
                              isUnlocked
                                  ? (isActive ? Icons.check_circle_outline_rounded : null)
                                  : Icons.lock_outline_rounded,
                              color: isActive ? previewPrimary : paletteLocal.outlineVariant,
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            t.name.split(' ').first,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: isActive ? paletteLocal.primary : paletteLocal.onSurfaceVariant,
                            ),
                          )
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Container(height: 1, color: paletteLocal.outlineVariant.withAlpha(60)),
                const SizedBox(height: 24),
                // Accessibility toggles
                _SettingToggle(
                  icon: Icons.contrast_rounded,
                  title: 'HIGH CONTRAST MODE',
                  subtitle: 'Use absolute black & white tones',
                  value: gameLocal.highContrastEnabled,
                  onChanged: (val) {
                    gameLocal.toggleHighContrast();
                    setModalState(() {});
                  },
                ),
                const SizedBox(height: 16),
                _SettingToggle(
                  icon: Icons.format_size_rounded,
                  title: 'LARGER FONTS',
                  subtitle: 'Increase board and numbers scale',
                  value: gameLocal.largeFontEnabled,
                  onChanged: (val) {
                    gameLocal.toggleLargeFont();
                    setModalState(() {});
                  },
                ),
                const SizedBox(height: 16),
                _SettingToggle(
                  icon: Icons.animation_rounded,
                  title: 'SMOOTH ANIMATIONS',
                  subtitle: 'Enable glow pulse and scale effects',
                  value: gameLocal.animationsEnabled,
                  onChanged: (val) {
                    gameLocal.toggleAnimations();
                    setModalState(() {});
                  },
                ),
                const SizedBox(height: 16),
                _SettingToggle(
                  icon: Icons.workspace_premium_rounded,
                  title: 'INSPECTOR SUBSCRIBER',
                  subtitle: gameLocal.isSubscribed
                      ? 'Active (Tap to Cancel)'
                      : 'Mock subscribe to unlock premium items',
                  value: gameLocal.isSubscribed,
                  onChanged: (val) {
                    if (val) {
                      gameLocal.purchaseSubscription();
                    } else {
                      gameLocal.cancelSubscription();
                    }
                    setModalState(() {});
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }
}

class _AchievementsView extends StatelessWidget {
  final GameProvider game;
  final ThemePalette palette;

  const _AchievementsView({required this.game, required this.palette});

  @override
  Widget build(BuildContext context) {
    final list = [
      {
        'id': 'flawless',
        'title': 'FLAWLESS RUN',
        'desc': 'Solve a 9x9 puzzle without making any mistakes.',
        'icon': Icons.star_rounded,
      },
      {
        'id': 'speed_demon',
        'title': 'SPEED DEMON',
        'desc': 'Solve a standard 9x9 puzzle in under 5 minutes.',
        'icon': Icons.speed_rounded,
      },
      {
        'id': 'pencil_master',
        'title': 'PENCIL MASTER',
        'desc': 'Place at least 15 notes during a puzzle solve.',
        'icon': Icons.edit_note_rounded,
      },
      {
        'id': 'explorer',
        'title': 'VARIANT EXPLORER',
        'desc': 'Solve at least one Mini 4x4 and one Diagonal 9x9 puzzle.',
        'icon': Icons.explore_rounded,
      },
    ];

    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, idx) {
        final item = list[idx];
        final id = item['id'] as String;
        final isUnlocked = game.achievements.contains(id);

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: palette.cellBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isUnlocked
                  ? palette.primary.withAlpha(80)
                  : palette.outlineVariant.withAlpha(30),
            ),
          ),
          child: Row(
            children: [
              Icon(
                item['icon'] as IconData,
                color: isUnlocked ? palette.primary : palette.outlineVariant,
                size: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'] as String,
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isUnlocked ? palette.onSurface : palette.outlineVariant,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item['desc'] as String,
                      style: TextStyle(
                        fontSize: 9,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isUnlocked)
                Icon(Icons.check_circle_outline_rounded,
                    color: palette.primary, size: 18),
            ],
          ),
        );
      },
    );
  }
}

class _LeaderboardsView extends StatelessWidget {
  final GameProvider game;
  final ThemePalette palette;

  const _LeaderboardsView({required this.game, required this.palette});

  @override
  Widget build(BuildContext context) {
    final list = game.generateDailyLeaderboard();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'GLOBAL DAILY CHALLENGE TIMES',
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final item = list[idx];
              final isUser = item['isUser'] as bool;
              final name = item['name'] as String;
              final time = item['time'] as int;

              final m = (time ~/ 60).toString().padLeft(2, '0');
              final s = (time % 60).toString().padLeft(2, '0');

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: isUser
                      ? palette.primary.withAlpha(20)
                      : palette.cellBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isUser
                        ? palette.primary
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          '#${idx + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isUser ? palette.primary : palette.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          name,
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 11,
                            fontWeight: isUser ? FontWeight.w700 : FontWeight.w600,
                            color: isUser ? palette.primary : palette.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '$m:$s',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isUser ? palette.primary : palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final palette = game.palette;

    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .displayLarge
              ?.copyWith(fontSize: 28, color: palette.primary),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 1.5,
            color: palette.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MenuCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
  });

  @override
  State<_MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends State<_MenuCard> {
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _pressed
              ? palette.primary.withAlpha(20)
              : palette.cellBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _pressed
                ? palette.primary
                : palette.outlineVariant.withAlpha(50),
            width: _pressed ? 1.5 : 1.0,
          ),
          boxShadow: _pressed && game.animationsEnabled
              ? [
                  BoxShadow(
                    color: palette.primary.withAlpha(45),
                    blurRadius: 15,
                  )
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.icon,
              color: _pressed ? palette.primary : palette.onSurfaceVariant,
              size: 24,
            ),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: game.largeFontEnabled ? 10 : 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: _pressed ? palette.primary : palette.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: game.largeFontEnabled ? 9 : 8,
                    color: palette.onSurfaceVariant.withAlpha(180),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final palette = game.palette;

    return Row(
      children: [
        Icon(icon, color: palette.onSurfaceVariant, size: 22),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: game.largeFontEnabled ? 13 : 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: palette.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: game.largeFontEnabled ? 10 : 9,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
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
    final game = context.watch<GameProvider>();
    final palette = game.palette;

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 26,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: value
              ? palette.primary.withAlpha(40)
              : palette.surfaceContainerHighest,
          border: Border.all(
            color: value
                ? palette.primary.withAlpha(100)
                : palette.outlineVariant,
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
              color: value ? palette.primary : palette.onSurfaceVariant,
              boxShadow: value && game.animationsEnabled
                  ? [
                      BoxShadow(
                        color: palette.primary.withAlpha(120),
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

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final palette = game.palette;

    return Center(
      child: Column(
        children: [
          Text(
            game.highContrastEnabled
                ? 'HIGH CONTRAST EDITION'
                : '${game.activeTheme.name} EDITION',
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 3,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 80,
            height: 1,
            color: palette.outlineVariant.withAlpha(60),
          ),
        ],
      ),
    );
  }
}

void _showMockCheckoutSheet({
  required BuildContext context,
  required String title,
  required String description,
  required String price,
  required VoidCallback onPurchase,
  required ThemePalette palette,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: palette.surfaceContainer,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 3,
            decoration: BoxDecoration(
              color: palette.outlineVariant,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              color: palette.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: palette.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          // Purchase button
          GestureDetector(
            onTap: () {
              onPurchase();
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle_outline_rounded, color: palette.primary),
                      const SizedBox(width: 12),
                      const Text('Purchase Successful! Upgrade active.'),
                    ],
                  ),
                  backgroundColor: palette.surfaceContainerHigh,
                ),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: palette.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  'UPGRADE NOW — $price',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: palette.onPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.of(ctx).pop(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'CANCEL',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                  color: palette.outlineVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
