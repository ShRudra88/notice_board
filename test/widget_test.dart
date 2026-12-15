import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/dio_mock_adapter.dart';
import 'package:notice_board/features/notices/data/notice_data_providers.dart';
import 'package:notice_board/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('NoticeBoard renders notices and expands in place on tap',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        child: ProviderScope(
          overrides: [
            dioMockAdapterProvider.overrideWith((ref) {
              return DioMockAdapter()..simulatedDelay = Duration.zero;
            }),
          ],
          child: const NoticeBoardApp(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('Class rescheduled'), findsOneWidget);

    // Tap unread notice to expand in place and mark read
    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(find.text('Math_Class_Schedule.pdf'), findsOneWidget);
  });
}
