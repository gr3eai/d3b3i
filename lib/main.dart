import 'package:flutter/material.dart';
import 'config/app_theme.dart';
import 'services/storage_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await StorageService.init();
  
  runApp(const NeonAgentHubApp());
}

class NeonAgentHubApp extends StatefulWidget {
  const NeonAgentHubApp({super.key});

  @override
  State<NeonAgentHubApp> createState() => _NeonAgentHubAppState();
}

class _NeonAgentHubAppState extends State<NeonAgentHubApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = StorageService.getThemeMode();
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
      StorageService.saveThemeMode(_isDarkMode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Neon Agent Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(onToggleTheme: _toggleTheme),
    );
  }
}
