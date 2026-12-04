import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:devfestahm26/app/app_theme.dart';
import 'package:devfestahm26/app/root_shell.dart';

class DevFestApp extends StatefulWidget {
  const DevFestApp({
    required this.preferences,
    this.animatedBackground = false,
    super.key,
  });

  final SharedPreferences preferences;
  final bool animatedBackground;

  @override
  State<DevFestApp> createState() => _DevFestAppState();
}

class _DevFestAppState extends State<DevFestApp> {
  static const _themeKey = 'themeMode';
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  late ThemeMode _themeMode;
  bool _savingTheme = false;

  @override
  void initState() {
    super.initState();
    final saved = widget.preferences.getString(_themeKey);
    _themeMode = switch (saved) {
      null || 'system' => ThemeMode.system,
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => _invalidTheme(saved),
    };
  }

  ThemeMode _invalidTheme(String value) {
    debugPrint('Unrecognized saved theme mode: $value');
    return ThemeMode.system;
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    if (_savingTheme || mode == _themeMode) return;
    setState(() => _savingTheme = true);
    try {
      final saved = await widget.preferences.setString(_themeKey, mode.name);
      if (!mounted) return;
      if (!saved) {
        _messengerKey.currentState!.showSnackBar(
          const SnackBar(content: Text('Could not save theme preference.')),
        );
        return;
      }
      setState(() => _themeMode = mode);
    } on PlatformException catch (error) {
      debugPrint('Could not save theme preference: $error');
      if (mounted) {
        _messengerKey.currentState!.showSnackBar(
          const SnackBar(content: Text('Could not save theme preference.')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingTheme = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevFest Ahmedabad 2026',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: RootShell(
        themeMode: _themeMode,
        themeSaving: _savingTheme,
        onThemeChanged: _setThemeMode,
        animatedBackground: widget.animatedBackground,
      ),
    );
  }
}
