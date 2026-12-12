import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZikriApp());
}

class ZikriApp extends StatelessWidget {
  const ZikriApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ألوان وهوية التطبيق الأساسية.
    const emerald = Color(0xFF12372D);
    const gold = Color(0xFFD8BD78);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ذِكري',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: emerald,
          brightness: Brightness.dark,
          primary: gold,
          surface: const Color(0xFF183D32),
        ),
        scaffoldBackgroundColor: const Color(0xFF0B211B),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B211B),
          foregroundColor: Color(0xFFF5EBD2),
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
