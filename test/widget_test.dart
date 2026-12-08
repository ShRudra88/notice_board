import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_board/main.dart';

void main() {
  testWidgets('NoticeBoard app loads title smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: NoticeBoardApp(),
      ),
    );

    await tester.pump();

    // Verify that NoticeBoard title exists
    expect(find.text('NoticeBoard'), findsWidgets);
  });
}
