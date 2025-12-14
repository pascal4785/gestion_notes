import 'package:flutter/material.dart';
import 'package:gestion_notes/pages/home_page.dart';
import 'package:gestion_notes/theme/app_theme.dart';
import 'package:gestion_notes/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const GestionNotesApp());
}

class GestionNotesApp extends StatefulWidget {
  const GestionNotesApp({Key? key}) : super(key: key);

  @override
  State<GestionNotesApp> createState() => _GestionNotesAppState();
}

class _GestionNotesAppState extends State<GestionNotesApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final saved = await StorageService.instance.getBool('theme_dark') ?? false;
    setState(() {
      _themeMode = saved ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
    StorageService.instance.setBool('theme_dark', isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Application de Gestion de Notes Étudiantes',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: HomePage(
        onToggleTheme: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}
