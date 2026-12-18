import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

enum NoticeCategory {
  all,
  classes,
  exams,
  general,
  events,
  emergency;

  static NoticeCategory fromJsonValue(String? value) {
    final normalized = (value ?? 'general').toLowerCase();
    return NoticeCategory.values.firstWhere(
      (c) => c.name.toLowerCase() == normalized,
      orElse: () => NoticeCategory.general,
    );
  }
}

extension NoticeCategoryX on NoticeCategory {
  String get translationKey {
    switch (this) {
      case NoticeCategory.all:
        return 'category_all';
      case NoticeCategory.classes:
        return 'category_classes';
      case NoticeCategory.exams:
        return 'category_exams';
      case NoticeCategory.general:
        return 'category_general';
      case NoticeCategory.events:
        return 'category_events';
      case NoticeCategory.emergency:
        return 'category_emergency';
    }
  }

  String get localizedLabel => translationKey.tr();

  Color colorOf(BuildContext context) {
    final semantic = context.semanticColors;
    final colorScheme = Theme.of(context).colorScheme;
    switch (this) {
      case NoticeCategory.all:
        return colorScheme.primary;
      case NoticeCategory.classes:
        return semantic.categoryClasses;
      case NoticeCategory.exams:
        return semantic.categoryExams;
      case NoticeCategory.general:
        return semantic.categoryGeneral;
      case NoticeCategory.events:
        return semantic.categoryEvents;
      case NoticeCategory.emergency:
        return semantic.categoryEmergency;
    }
  }

  IconData get icon {
    switch (this) {
      case NoticeCategory.all:
        return Icons.grid_view_rounded;
      case NoticeCategory.classes:
        return Icons.menu_book_rounded;
      case NoticeCategory.exams:
        return Icons.assignment_rounded;
      case NoticeCategory.general:
        return Icons.campaign_rounded;
      case NoticeCategory.events:
        return Icons.event_rounded;
      case NoticeCategory.emergency:
        return Icons.warning_amber_rounded;
    }
  }
}
