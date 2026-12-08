import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/notices/presentation/screens/notice_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: NoticeBoardApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const NoticeListScreen(),
    ),
  ],
);

class NoticeBoardApp extends StatelessWidget {
  const NoticeBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0891B2);
    const lightBg = Color(0xFFE6F6FA);
    const darkBg = Color(0xFF0F2530);
    const errorRed = Color(0xFFE5484D);

    return MaterialApp.router(
      title: 'NoticeBoard',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryTeal,
          brightness: Brightness.light,
          primary: primaryTeal,
          surface: const Color(0xFFF8F9FA),
          surfaceContainerHighest: lightBg,
          error: errorRed,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryTeal,
          brightness: Brightness.dark,
          surface: darkBg,
          surfaceContainerHighest: const Color(0xFF1E3847),
          error: errorRed,
        ),
        scaffoldBackgroundColor: darkBg,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      themeMode: ThemeMode.system,
    );
  }
}
