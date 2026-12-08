import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_localizations.dart';

const String _langKey = 'user_language_preference';

class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier() : super(AppLanguage.en) {
    _loadLanguagePreference();
  }

  Future<void> _loadLanguagePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final langStr = prefs.getString(_langKey);
    if (langStr == 'bn') {
      state = AppLanguage.bn;
    } else {
      state = AppLanguage.en;
    }
  }

  Future<void> toggleLanguage() async {
    final newLang = state == AppLanguage.en ? AppLanguage.bn : AppLanguage.en;
    state = newLang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, newLang.name);
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, language.name);
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>((ref) {
  return LanguageNotifier();
});

final appStringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(languageProvider);
  return AppStrings(lang);
});
