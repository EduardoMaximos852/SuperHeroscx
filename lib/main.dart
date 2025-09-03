// main.dart
import 'package:flutter/material.dart';
import 'package:myapp/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(SuperHeroesApp());
}

class SuperHeroesApp extends StatelessWidget {
  const SuperHeroesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SuperHeroes 2025',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.deepPurpleAccent,
        scaffoldBackgroundColor: Color(0xFF121212),
        colorScheme: ColorScheme.dark(secondary: Colors.cyanAccent),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
          bodySmall: TextStyle(color: Colors.white70),
        ),
      ),

      debugShowCheckedModeBanner: false,
      home: MainScreen(),
    );
  }
}
