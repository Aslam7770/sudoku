import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/game_provider.dart';
import 'screens/main_menu_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF131313),
    ),
  );
  runApp(const MinimalSudokuApp());
}

class MinimalSudokuApp extends StatelessWidget {
  const MinimalSudokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameProvider(),
      child: Consumer<GameProvider>(
        builder: (context, game, child) {
          return MaterialApp(
            title: 'Minimal Sudoku',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.buildTheme(
              game.activeTheme,
              isHighContrast: game.highContrastEnabled,
              isLargeFont: game.largeFontEnabled,
            ),
            home: const MainMenuScreen(),
          );
        },
      ),
    );
  }
}
