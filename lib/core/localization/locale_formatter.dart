import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LocaleFormatter {
  static const List<String> _bnDigits = [
    '০',
    '১',
    '২',
    '৩',
    '৪',
    '৫',
    '৬',
    '৭',
    '৮',
    '৯',
  ];

  static String formatNumber(int number, String languageCode) {
    final raw = number.toString();
    if (languageCode != 'bn') return raw;
    return raw.split('').map((ch) {
      final parsed = int.tryParse(ch);
      return parsed != null ? _bnDigits[parsed] : ch;
    }).join();
  }

  static String formatUnreadCount(int count, Locale locale) {
    final formatted = formatNumber(count, locale.languageCode);
    return 'unread_count'.tr(namedArgs: {'count': formatted});
  }

  static String formatTotalNotices(int count, Locale locale) {
    final formatted = formatNumber(count, locale.languageCode);
    return 'total_notices'.tr(namedArgs: {'count': formatted});
  }

  static String formatRelativeTime(
    DateTime dateTime,
    Locale locale, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final difference = reference.difference(dateTime);
    final lang = locale.languageCode;

    if (difference.isNegative) {
      final day = formatNumber(dateTime.day, lang);
      final month = formatNumber(dateTime.month, lang);
      final year = formatNumber(dateTime.year, lang);
      return '$day/$month/$year';
    }
    if (difference.inMinutes < 1) {
      return 'time_just_now'.tr();
    }
    if (difference.inMinutes < 60) {
      return 'time_minutes_ago'.tr(
        namedArgs: {'count': formatNumber(difference.inMinutes, lang)},
      );
    }
    if (difference.inHours < 24) {
      return 'time_hours_ago'.tr(
        namedArgs: {'count': formatNumber(difference.inHours, lang)},
      );
    }
    if (difference.inDays == 1) {
      return 'time_yesterday'.tr();
    }
    if (difference.inDays < 7) {
      return 'time_days_ago'.tr(
        namedArgs: {'count': formatNumber(difference.inDays, lang)},
      );
    }

    final day = formatNumber(dateTime.day, lang);
    final month = formatNumber(dateTime.month, lang);
    final year = formatNumber(dateTime.year, lang);
    return '$day/$month/$year';
  }
}
