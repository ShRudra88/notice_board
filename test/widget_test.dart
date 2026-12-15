import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/dio_mock_adapter.dart';
import 'package:notice_board/features/notices/data/notice_data_providers.dart';
import 'package:notice_board/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DiskAssetLoader extends AssetLoader {
  const _DiskAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('$path/${locale.languageCode}.json');
    final raw = file.readAsStringSync();
    return jsonDecode(raw) as Map<String, dynamic>;
  }
}

void main() {
  late String mockNoticesJson;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    mockNoticesJson = File('assets/mock/notices.json').readAsStringSync();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Duration delay = Duration.zero,
    String? jsonOverride,
    Locale startLocale = const Locale('en'),
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearPlatformBrightnessTestValue();
    });

    await tester.pumpWidget(
      EasyLocalization(
        key: UniqueKey(),
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        assetLoader: const _DiskAssetLoader(),
        fallbackLocale: const Locale('en'),
        startLocale: startLocale,
        child: ProviderScope(
          overrides: [
            dioMockAdapterProvider.overrideWith((ref) {
              return DioMockAdapter(
                loadJson: () async => jsonOverride ?? mockNoticesJson,
              )..simulatedDelay = delay;
            }),
          ],
          child: const NoticeBoardApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders notices, expands in place on tap, and updates badge',
      (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('6'), findsWidgets);
    expect(find.text('Class rescheduled'), findsOneWidget);

    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(find.text('5'), findsWidgets);
    expect(find.text('Math_Class_Schedule.pdf'), findsOneWidget);
  });

  testWidgets(
      'Mark all read shows Unread empty state ("You\'re all caught up")',
      (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets(
      'shows friendly Empty State ("No notices yet") when inbox is empty',
      (WidgetTester tester) async {
    await pumpApp(
      tester,
      jsonOverride: '{"notices": []}',
    );

    expect(find.text('No notices yet'), findsOneWidget);
    expect(
      find.text('New notices from your school show up here'),
      findsOneWidget,
    );
  });

  testWidgets('debug fail switch triggers rollback snackbar with RETRY',
      (WidgetTester tester) async {
    await pumpApp(tester);

    // Arm single-shot debug failure
    await tester.tap(find.byIcon(Icons.bug_report_outlined));
    await tester.pumpAndSettle();

    // Tap unread notice -> optimistic update fails & rolls back
    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.text('6'), findsWidgets);
  });

  testWidgets('debug fail switch + pull to refresh shows Error State & Retry',
      (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.bug_report_outlined));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).last, const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(
      find.text('Check your connection and try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('DioException'), findsNothing);

    // Retry recovers cleanly
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('renders cleanly in Bangla & Dark Mode at 360px phone width',
      (WidgetTester tester) async {
    await pumpApp(
      tester,
      startLocale: const Locale('bn'),
      brightness: Brightness.dark,
    );

    expect(find.text('নোটিশ বোর্ড'), findsOneWidget);
    expect(find.text('ক্লাসের সময় পরিবর্তন'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
