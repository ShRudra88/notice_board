import 'package:flutter/material.dart';

enum NoticeCategory {
  all,
  classes,
  exams,
  general,
  events,
  emergency,
}

extension NoticeCategoryX on NoticeCategory {
  String get labelEn {
    switch (this) {
      case NoticeCategory.all:
        return 'All';
      case NoticeCategory.classes:
        return 'Classes';
      case NoticeCategory.exams:
        return 'Exams';
      case NoticeCategory.general:
        return 'General';
      case NoticeCategory.events:
        return 'Events';
      case NoticeCategory.emergency:
        return 'Emergency';
    }
  }

  String get labelBn {
    switch (this) {
      case NoticeCategory.all:
        return 'সব';
      case NoticeCategory.classes:
        return 'ক্লাস';
      case NoticeCategory.exams:
        return 'পরীক্ষা';
      case NoticeCategory.general:
        return 'সাধারণ';
      case NoticeCategory.events:
        return 'ইভেন্ট';
      case NoticeCategory.emergency:
        return 'জরুরি';
    }
  }

  Color get color {
    switch (this) {
      case NoticeCategory.all:
        return const Color(0xFF0891B2);
      case NoticeCategory.classes:
        return const Color(0xFF0284C7); // Sky Blue
      case NoticeCategory.exams:
        return const Color(0xFF7C3AED); // Purple
      case NoticeCategory.general:
        return const Color(0xFF059669); // Emerald Green
      case NoticeCategory.events:
        return const Color(0xFFD97706); // Amber
      case NoticeCategory.emergency:
        return const Color(0xFFE5484D); // Accent Red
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
        return Icons.info_outline_rounded;
      case NoticeCategory.events:
        return Icons.event_rounded;
      case NoticeCategory.emergency:
        return Icons.warning_amber_rounded;
    }
  }
}
