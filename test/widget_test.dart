import 'package:devfestahm26/app/app_theme.dart';
import 'package:devfestahm26/app/devfest_app.dart';
import 'package:devfestahm26/app/domain/track.dart';
import 'package:devfestahm26/features/schedule/presentation/widgets/schedule_event_card.dart';
import 'package:devfestahm26/features/speakers/data/devfest_speakers.dart';
import 'package:devfestahm26/features/speakers/domain/speaker.dart';
import 'package:devfestahm26/features/speakers/presentation/widgets/speaker_avatar.dart';
import 'package:devfestahm26/features/speakers/presentation/widgets/speaker_card.dart';
import 'package:devfestahm26/features/speakers/presentation/widgets/speaker_detail_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('high contrast uses an opaque speaker card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(highContrast: true),
          child: SpeakerCard(speaker: devfestSpeakers.first, onTap: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final cardMaterial = find
        .descendant(
          of: find.byType(SpeakerCard),
          matching: find.byType(Material),
        )
        .first;
    expect(
      tester.widget<Material>(cardMaterial).color,
      AppColors.light.surface,
    );
  });

  testWidgets('about links open external websites', (tester) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    MethodCall? launchCall;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      launchCall = call;
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('About this app'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('https://devfest26.gdgahmedabad.com/'));
    await tester.pumpAndSettle();

    expect(launchCall?.method, 'launch');
    expect(
      launchCall?.arguments,
      containsPair('url', 'https://devfest26.gdgahmedabad.com/'),
    );
    expect(launchCall?.arguments, containsPair('useWebView', false));
    expect(launchCall?.arguments, containsPair('useSafariVC', false));
    expect(find.text('Could not open website'), findsNothing);

    await tester.tap(find.text('https://tirth.today'));
    await tester.pumpAndSettle();
    expect(launchCall?.arguments, containsPair('url', 'https://tirth.today/'));
  });

  testWidgets('failed source launch shows a copyable URL', (tester) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => false);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('About this app'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('https://devfest26.gdgahmedabad.com/'));
    await tester.pumpAndSettle();

    expect(find.text('Could not open website'), findsOneWidget);
    expect(
      find.widgetWithText(
        SelectableText,
        'https://devfest26.gdgahmedabad.com/',
      ),
      findsOneWidget,
    );
  });

  testWidgets('about dialog shows the source and offline disclaimer', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('About this app'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This unofficial app was made for convenient access to the schedule and speakers, including offline use.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Information is a bundled snapshot and may change. Check the official website for the latest details.',
      ),
      findsOneWidget,
    );
    expect(find.text('https://devfest26.gdgahmedabad.com/'), findsOneWidget);
    expect(find.text('Made with ❤️ by '), findsOneWidget);
    expect(find.text('https://tirth.today'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('https://devfest26.gdgahmedabad.com/'), findsNothing);
    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('About this app'), findsOneWidget);
  });

  testWidgets('theme control stays centered and pinned across sections', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();
    expect(find.text('DevFestAhm26'), findsOneWidget);
    expect(find.text('Unofficial app'), findsOneWidget);
    final theme = find.byKey(const ValueKey('theme-toggle'));
    final initialPosition = tester.getCenter(theme);
    expect(
      initialPosition.dx,
      tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
    );

    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(tester.getCenter(theme), initialPosition);

    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();
    expect(find.text('DevFestAhm26'), findsOneWidget);
    expect(find.text('Unofficial app'), findsOneWidget);
    expect(tester.getCenter(theme), initialPosition);
    await tester.tap(theme);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Theme: light. Tap for dark'), findsOneWidget);
    expect(find.byType(PopupMenuButton<ThemeMode>), findsNothing);
  });

  testWidgets(
    'theme button cycles and persists while system follows the device',
    (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final preferences = await SharedPreferences.getInstance();
      await tester.pumpWidget(DevFestApp(preferences: preferences));
      await tester.pumpAndSettle();

      final theme = find.byKey(const ValueKey('theme-toggle'));
      expect(find.byTooltip('Theme: system. Tap for light'), findsOneWidget);

      await tester.tap(theme);
      await tester.pumpAndSettle();
      expect(preferences.getString('themeMode'), 'light');
      expect(find.byTooltip('Theme: light. Tap for dark'), findsOneWidget);
      await tester.tap(theme);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.dark,
      );
      expect(preferences.getString('themeMode'), 'dark');

      await tester.pumpWidget(const SizedBox.shrink());
      await preferences.reload();
      await tester.pumpWidget(
        DevFestApp(preferences: await SharedPreferences.getInstance()),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Theme: dark. Tap for system'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.dark,
      );

      await tester.tap(theme);
      await tester.pumpAndSettle();
      expect(preferences.getString('themeMode'), 'system');
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.light,
      );
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.dark,
      );
    },
  );

  test('theme text and badges remain readable', () {
    double contrast(Color a, Color b) {
      final l1 = a.computeLuminance();
      final l2 = b.computeLuminance();
      return ((l1 > l2 ? l1 : l2) + 0.05) / ((l1 < l2 ? l1 : l2) + 0.05);
    }

    for (final brightness in Brightness.values) {
      final colors = brightness == Brightness.light
          ? AppColors.light
          : AppColors.dark;
      for (final background in [colors.surface, colors.surfaceMuted]) {
        for (final text in [
          colors.textPrimary,
          colors.textSecondary,
          colors.textMuted,
        ]) {
          expect(contrast(text, background), greaterThanOrEqualTo(4.5));
        }
      }
      for (final accent in [
        for (final track in Track.values)
          AppTheme.trackAccent(track, brightness),
        AppTheme.trackAccent(null, brightness),
        AppTheme.breakAccent(brightness),
      ]) {
        final badge = Color.alphaBlend(
          accent.withValues(alpha: 0.16),
          colors.surface,
        );
        expect(contrast(accent, badge), greaterThanOrEqualTo(4.5));
      }
    }
  });

  testWidgets('all speaker photo assets are bundled', (tester) async {
    for (final speaker in devfestSpeakers) {
      expect(speaker.photoAsset, isNotNull, reason: speaker.name);
      final bytes = await rootBundle.load(speaker.photoAsset!);
      expect(bytes.lengthInBytes, greaterThan(0), reason: speaker.name);
    }
  });

  testWidgets('speaker avatar falls back to initials without a photo', (
    tester,
  ) async {
    const speaker = Speaker(
      id: 'example',
      name: 'Example Speaker',
      bio: '',
      sessions: [],
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SpeakerAvatar(
            speaker: speaker,
            accent: Colors.blue,
            radius: 26,
            fontSize: 16,
          ),
        ),
      ),
    );
    expect(find.text('ES'), findsOneWidget);
    expect(
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).foregroundImage,
      isNull,
    );
  });

  testWidgets('shows the bundled DevFest schedule', (tester) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Registration and breakfast'), findsOneWidget);
    expect(find.text('Harish Kotra'), findsOneWidget);
  });

  testWidgets('search finds a speaker and narrows the agenda', (tester) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('schedule-search')),
      'Harish Kotra',
    );
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(ScheduleEventCard, 'Harish Kotra'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ScheduleEventCard, 'Kartikey Rawat'),
      findsNothing,
    );
    expect(find.text('1 event'), findsOneWidget);
  });

  testWidgets('track filters show only matching sessions', (tester) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    final workshopFilter = find.byKey(const ValueKey('track-filter-Workshop'));
    await Scrollable.ensureVisible(
      tester.element(workshopFilter),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(workshopFilter);
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(ScheduleEventCard, 'Harish Kotra'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ScheduleEventCard, 'Vrijraj Singh'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ScheduleEventCard, 'Asmita Khuspe'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ScheduleEventCard, 'Kartikey Rawat'),
      findsNothing,
    );
  });

  testWidgets('room filter combines with search and track filters', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('room-filter-Ganga (G1)')));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(ScheduleEventCard, 'Raza Noorani'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ScheduleEventCard, 'Kartikey Rawat'),
      findsNothing,
    );
    expect(
      find.widgetWithText(ScheduleEventCard, 'Registration and breakfast'),
      findsNothing,
    );

    await tester.enterText(
      find.byKey(const ValueKey('schedule-search')),
      'Raza',
    );
    await tester.pumpAndSettle();
    expect(find.text('1 event'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('track-filter-Mobile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('empty-schedule')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('schedule-search')), '');
    await tester.tap(find.byKey(const ValueKey('room-filter-all')));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(ScheduleEventCard, 'Kartikey Rawat'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ScheduleEventCard, 'Raza Noorani'),
      findsNothing,
    );
  });

  testWidgets('bottom navigation switches between schedule and speakers', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('schedule-search')), findsOneWidget);
    expect(find.byKey(const ValueKey('speaker-search')), findsNothing);

    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('speaker-search')), findsOneWidget);
    expect(find.byKey(const ValueKey('schedule-search')), findsNothing);

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('schedule-search')), findsOneWidget);
    expect(find.byKey(const ValueKey('speaker-search')), findsNothing);
  });

  testWidgets('shows the bundled speaker directory', (tester) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();

    expect(find.text('Aarti Tiwari'), findsOneWidget);
    expect(find.text('Software Engineer 2 · Microsoft'), findsOneWidget);
  });

  testWidgets('speaker search narrows the directory to a match', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('speaker-search')),
      'Harish Kotra',
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(SpeakerCard, 'Harish Kotra'), findsOneWidget);
    expect(find.widgetWithText(SpeakerCard, 'Aarti Tiwari'), findsNothing);
    expect(find.text('1 speaker'), findsOneWidget);
  });

  testWidgets('speaker track filter narrows to matching speakers', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();

    final workshopFilter = find.byKey(
      const ValueKey('speaker-track-filter-Workshop'),
    );
    await Scrollable.ensureVisible(
      tester.element(workshopFilter),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(workshopFilter);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(SpeakerCard, 'Harish Kotra'), findsOneWidget);
    expect(find.widgetWithText(SpeakerCard, 'Vrijraj Singh'), findsOneWidget);
    expect(find.widgetWithText(SpeakerCard, 'Asmita Khuspe'), findsOneWidget);
    expect(find.widgetWithText(SpeakerCard, 'Kartikey Rawat'), findsNothing);
  });

  testWidgets(
    'speaker location filter combines with search and track filters',
    (tester) async {
      await tester.pumpWidget(
        DevFestApp(preferences: await SharedPreferences.getInstance()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Speakers'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('speaker-location-filter-Ahmedabad, India')),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SpeakerCard, 'Deep Trivedi'), findsOneWidget);
      expect(find.widgetWithText(SpeakerCard, 'Aarti Tiwari'), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('speaker-search')),
        'Deep Trivedi',
      );
      await tester.pumpAndSettle();
      expect(find.text('1 speaker'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('speaker-track-filter-Mobile')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('empty-speakers')), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('speaker-search')),
        'Belal',
      );
      await tester.tap(
        find.byKey(const ValueKey('speaker-location-filter-all')),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SpeakerCard, 'Belal Khan'), findsOneWidget);
      expect(find.text('1 speaker'), findsOneWidget);
    },
  );

  testWidgets('merged locations include the correct speakers', (tester) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();

    Future<void> selectLocation(String location) async {
      final filter = find.byKey(ValueKey('speaker-location-filter-$location'));
      await Scrollable.ensureVisible(tester.element(filter), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(filter);
      await tester.pumpAndSettle();
    }

    await selectLocation('Bengaluru, India');
    expect(find.widgetWithText(SpeakerCard, 'Aarti Tiwari'), findsOneWidget);
    expect(find.widgetWithText(SpeakerCard, 'Kartikey Rawat'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('speaker-location-filter-Bangalore, India')),
      findsNothing,
    );

    await selectLocation('Rajkot, India');
    expect(
      find.widgetWithText(SpeakerCard, 'Kishan Manavadariya'),
      findsOneWidget,
    );
    expect(find.widgetWithText(SpeakerCard, 'Piyush Kasundra'), findsOneWidget);
    expect(
      find.byKey(
        const ValueKey('speaker-location-filter-Rajkot, Gujarat, India'),
      ),
      findsNothing,
    );

    await selectLocation('Ahmedabad, India');
    expect(find.widgetWithText(SpeakerCard, 'Jalpesh Vadgama'), findsOneWidget);
  });

  testWidgets('GDE speakers are highlighted in the list and details', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();

    for (final name in ['Belal Khan', 'Burhanuddin Rashid', 'Vivek Yadav']) {
      expect(
        find.descendant(
          of: find.widgetWithText(SpeakerCard, name),
          matching: find.text('GDE'),
        ),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(
        of: find.widgetWithText(SpeakerCard, 'Asmita Khuspe'),
        matching: find.text('GDE'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(SpeakerCard, 'Aarti Tiwari'),
        matching: find.text('GDE'),
      ),
      findsNothing,
    );

    await tester.enterText(
      find.byKey(const ValueKey('speaker-search')),
      'Burhanuddin Rashid',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SpeakerCard, 'Burhanuddin Rashid'));
    await tester.pumpAndSettle();
    expect(find.byType(SpeakerDetailPage), findsOneWidget);
    expect(find.text('GDE'), findsOneWidget);
    expect(find.byTooltip('Google Developer Expert'), findsOneWidget);
  });

  testWidgets('tapping a speaker opens their bio and session details', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('speaker-search')),
      'Aarti Tiwari',
    );
    await tester.pumpAndSettle();

    final cardAvatar = find.descendant(
      of: find.widgetWithText(SpeakerCard, 'Aarti Tiwari'),
      matching: find.byType(CircleAvatar),
    );
    expect(
      tester.widget<CircleAvatar>(cardAvatar).foregroundImage,
      const AssetImage('assets/speakers/aarti-tiwari.webp'),
    );

    await tester.tap(find.widgetWithText(SpeakerCard, 'Aarti Tiwari'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(SpeakerDetailPage),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CircleAvatar &&
              widget.radius == 30 &&
              widget.foregroundImage ==
                  const AssetImage('assets/speakers/aarti-tiwari.webp'),
        ),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('around 8 years of experience'), findsOneWidget);
    expect(find.textContaining('Zero Tokens, Zero Latency'), findsWidgets);
  });

  testWidgets('interactive controls meet accessibility guidelines', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('follows the system dark mode setting', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();

    final theme = Theme.of(tester.element(find.byType(Scaffold).first));
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppColors.dark.pageBackground);
    expect(
      theme.extension<AppColors>()?.textPrimary,
      AppColors.dark.textPrimary,
    );
  });

  testWidgets('speaker avatar flies to the detail page and back', (
    tester,
  ) async {
    await tester.pumpWidget(
      DevFestApp(preferences: await SharedPreferences.getInstance()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Speakers'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(SpeakerCard, 'Aarti Tiwari'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.byType(Hero), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.byType(SpeakerDetailPage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SpeakerDetailPage), findsNothing);
    expect(find.widgetWithText(SpeakerCard, 'Aarti Tiwari'), findsOneWidget);
  });

  testWidgets('animated background keeps the app usable', (tester) async {
    await tester.pumpWidget(
      DevFestApp(
        preferences: await SharedPreferences.getInstance(),
        animatedBackground: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Speakers'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('speaker-search')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
