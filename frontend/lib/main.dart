import 'package:flutter/material.dart';
import 'screens/main_movie_screen.dart';
import 'services/storage_service.dart';

void main() => runApp(const MovieFinderApp());

class MovieFinderApp extends StatefulWidget {
  const MovieFinderApp({super.key});

  @override
  State<MovieFinderApp> createState() => _MovieFinderAppState();
}

class _MovieFinderAppState extends State<MovieFinderApp> {
  bool isDarkMode = true;
  Color currentThemeColor = Colors.deepPurple;
  bool _isLoadingStorage = true;

  final List<Color> themeColors = [
    Colors.deepPurple, Colors.blue, Colors.teal, Colors.green,
    Colors.amber, Colors.orange, Colors.deepOrange, Colors.red,
    Colors.pink, Colors.purple, Colors.indigo, Colors.cyan,
  ];

  @override
  void initState() {
    super.initState();
    _initLocalStorage();
  }

  Future<void> _initLocalStorage() async {
    final themeSettings = await StorageService.loadThemeSettings(Colors.deepPurple);
    setState(() {
      isDarkMode = themeSettings['isDarkMode'] as bool;
      currentThemeColor = themeSettings['themeColor'] as Color;
      _isLoadingStorage = false;
    });
  }

  void _updateThemeSettings({bool? dark, Color? color}) {
    setState(() {
      if (dark != null) isDarkMode = dark;
      if (color != null) currentThemeColor = color;
    });
    StorageService.saveThemeSettings(isDarkMode: isDarkMode, color: currentThemeColor);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingStorage) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'NLP Movie Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
        primaryColor: currentThemeColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: currentThemeColor,
          brightness: isDarkMode ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: MainMovieScreen(
        isDarkMode: isDarkMode,
        currentThemeColor: currentThemeColor,
        themeColors: themeColors,
        onThemeModeChanged: (val) => _updateThemeSettings(dark: val),
        onColorChanged: (color) => _updateThemeSettings(color: color),
      ),
    );
  }
}
