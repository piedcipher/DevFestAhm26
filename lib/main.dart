import 'package:flutter/widgets.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:devfestahm26/app/devfest_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlass.precache();
  final preferences = await SharedPreferences.getInstance();
  runApp(DevFestApp(preferences: preferences, animatedBackground: true));
}
