import 'package:flutter/material.dart';
import 'package:memory_cards/utils/app_settings.dart';
import 'screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'utils/notification_service.dart';
import 'package:memory_cards/utils/app_settings.dart';
import 'package:memory_cards/screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Required before async setup
  await NotificationService.instance.init();
  runApp(const MemoryCardsApp());
}

class MemoryCardsApp extends StatelessWidget {
  const MemoryCardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: christmasMode,
      builder: (context, isChristmas, child) {
        return MaterialApp(
          title: 'Jekabs ir kruts',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: isChristmas
                  ? Colors.red
                  : const Color.fromARGB(255, 0, 71, 7),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            cardTheme: const CardThemeData(
              elevation: 2,
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}
