import 'package:flutter/services.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:devfestahm26/app/app_theme.dart';
import 'package:devfestahm26/app/domain/track.dart';
import 'package:devfestahm26/app/widgets/aurora_background.dart';
import 'package:devfestahm26/features/schedule/presentation/schedule_screen.dart';
import 'package:devfestahm26/features/speakers/presentation/speakers_screen.dart';

/// Hosts the two top-level sections — Schedule and Speakers — behind a
/// bottom navigation bar, preserving each screen's state when switching.
class RootShell extends StatefulWidget {
  const RootShell({
    required this.themeMode,
    required this.themeSaving,
    required this.onThemeChanged,
    this.animatedBackground = false,
    super.key,
  });

  final ThemeMode themeMode;
  final bool themeSaving;
  final ValueChanged<ThemeMode> onThemeChanged;
  final bool animatedBackground;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell>
    with SingleTickerProviderStateMixin {
  static const _headerHeight = 56.0;
  static const _navHeight = 72.0;

  final _backdropKey = BackdropKey();
  int _selectedIndex = 0;
  late final AnimationController _pageController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final Animation<double> _pageCurve = CurvedAnimation(
    parent: _pageController,
    curve: Curves.easeOutCubic,
  );

  void _selectPage(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    if (!MediaQuery.disableAnimationsOf(context)) {
      _pageController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.event_note_outlined),
      selectedIcon: Icon(Icons.event_note_rounded),
      label: 'Schedule',
    ),
    NavigationDestination(
      icon: Icon(Icons.groups_outlined),
      selectedIcon: Icon(Icons.groups_rounded),
      label: 'Speakers',
    ),
  ];

  Future<void> _openWebsite(BuildContext context, Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) _showLaunchError(context, uri);
    } on PlatformException catch (error) {
      debugPrint('Could not open $uri: $error');
      if (context.mounted) _showLaunchError(context, uri);
    }
  }

  void _showLaunchError(BuildContext context, Uri uri) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Could not open website'),
        content: SelectableText(uri.toString()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final highContrast = MediaQuery.highContrastOf(context);
    final (nextMode, icon) = switch (widget.themeMode) {
      ThemeMode.system => (ThemeMode.light, Icons.brightness_auto_outlined),
      ThemeMode.light => (ThemeMode.dark, Icons.light_mode_outlined),
      ThemeMode.dark => (ThemeMode.system, Icons.dark_mode_outlined),
    };
    final media = MediaQuery.of(context);
    final brightness = Theme.of(context).brightness;
    final glassSettings = LiquidGlassSettings.ios27Regular(
      brightness: brightness,
      tintAmount: 1,
    );
    final background = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              Theme.of(context).colorScheme.primary.withValues(
                alpha: brightness == Brightness.dark ? 0.05 : 0.10,
              ),
              colors.pageBackground,
            ),
            colors.pageBackground,
            colors.surfaceMuted,
          ],
        ),
      ),
    );
    final topInset = media.padding.top + _headerHeight + 16;
    final bottomInset = media.padding.bottom + _navHeight + 16;
    Widget glass(Widget child, double radius) => highContrast
        ? Material(
            color: context.glassSurface,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(radius),
              side: BorderSide(color: colors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          )
        : LiquidGlassLayer(
            settings: glassSettings,
            backdropKey: _backdropKey,
            child: LiquidGlass(
              shape: LiquidRoundedSuperellipse(borderRadius: radius),
              child: ColoredBox(
                color: colors.surface.withValues(alpha: 0.6),
                child: child,
              ),
            ),
          );
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.animatedBackground && !highContrast)
            AuroraBackground(
              base: colors.pageBackground,
              colorA: Theme.of(context).colorScheme.primary,
              colorB: AppTheme.trackAccent(Track.mobile, brightness),
              strength: brightness == Brightness.dark ? 0.16 : 0.14,
              fallback: background,
            )
          else
            background,
          MediaQuery(
            data: media.copyWith(
              padding: media.padding.copyWith(
                top: topInset,
                bottom: bottomInset,
              ),
            ),
            child: FadeTransition(
              opacity: _pageCurve,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.03),
                  end: Offset.zero,
                ).animate(_pageCurve),
                child: IndexedStack(
                  index: _selectedIndex,
                  children: const [ScheduleScreen(), SpeakersScreen()],
                ),
              ),
            ),
          ),
          Positioned(
            top: media.padding.top + 8,
            left: 12,
            right: 12,
            height: _headerHeight,
            child: glass(
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DevFestAhm26',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: brightness == Brightness.dark
                                      ? Colors.white
                                      : null,
                                ),
                          ),
                          Text(
                            'Unofficial app',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: brightness == Brightness.dark
                                      ? Colors.white
                                      : null,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('theme-toggle'),
                    tooltip:
                        'Theme: ${widget.themeMode.name}. Tap for ${nextMode.name}',
                    onPressed: widget.themeSaving
                        ? null
                        : () => widget.onThemeChanged(nextMode),
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      transitionBuilder: (child, animation) =>
                          RotationTransition(
                            turns: Tween<double>(
                              begin: 0.75,
                              end: 1,
                            ).animate(animation),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          ),
                      child: Icon(icon, key: ValueKey(icon)),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 20),
                        child: IconButton(
                          tooltip: 'About this app',
                          icon: const Icon(Icons.info_outline_rounded),
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('About this app'),
                              content: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'This unofficial app was made for convenient access to the schedule and speakers, including offline use.',
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Information is a bundled snapshot and may change. Check the official website for the latest details.',
                                    ),
                                    const SizedBox(height: 12),
                                    const Text('Data source:'),
                                    TextButton(
                                      onPressed: () => _openWebsite(
                                        dialogContext,
                                        Uri.https(
                                          'devfest26.gdgahmedabad.com',
                                          '/',
                                        ),
                                      ),
                                      child: const Text(
                                        'https://devfest26.gdgahmedabad.com/',
                                        style: TextStyle(
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        const Text('Made with ❤️ by '),
                                        TextButton(
                                          onPressed: () => _openWebsite(
                                            dialogContext,
                                            Uri.https('tirth.today', '/'),
                                          ),
                                          child: const Text(
                                            'tirth.today',
                                            style: TextStyle(
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              28,
            ),
          ),
          Positioned(
            bottom: media.padding.bottom + 8,
            left: 24,
            right: 24,
            height: _navHeight,
            child: glass(
              NavigationBar(
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                selectedIndex: _selectedIndex,
                onDestinationSelected: _selectPage,
                destinations: _destinations,
              ),
              32,
            ),
          ),
        ],
      ),
    );
  }
}
