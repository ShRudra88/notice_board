import 'package:flutter/material.dart';

enum NoticeCategory {
  all,
  academic,
  exam,
  event,
  emergency,
  general,
}

extension NoticeCategoryX on NoticeCategory {
  String get labelEn {
    switch (this) {
      case NoticeCategory.all:
        return 'All';
      case NoticeCategory.academic:
        return 'Academic';
      case NoticeCategory.exam:
        return 'Exam';
      case NoticeCategory.event:
        return 'Events';
      case NoticeCategory.emergency:
        return 'Emergency';
      case NoticeCategory.general:
        return 'General';
    }
  }

  String get labelBn {
    switch (this) {
      case NoticeCategory.all:
        return 'সব';
      case NoticeCategory.academic:
        return 'একাডেমিক';
      case NoticeCategory.exam:
        return 'পরীক্ষা';
      case NoticeCategory.event:
        return 'ইভেন্ট';
      case NoticeCategory.emergency:
        return 'জরুরি';
      case NoticeCategory.general:
        return 'সাধারণ';
    }
  }

  Color get color {
    switch (this) {
      case NoticeCategory.all:
        return Colors.blueGrey;
      case NoticeCategory.academic:
        return const Color(0xFF1E88E5); // Blue
      case NoticeCategory.exam:
        return const Color(0xFF8E24AA); // Purple
      case NoticeCategory.event:
        return const Color(0xFF43A047); // Green
      case NoticeCategory.emergency:
        return const Color(0xFFE53935); // Red
      case NoticeCategory.general:
        return const Color(0xFFFB8C00); // Orange
    }
  }

  IconData get icon {
    switch (this) {
      case NoticeCategory.all:
        return Icons.grid_view_rounded;
      case NoticeCategory.academic:
        return Icons.school_rounded;
      case NoticeCategory.exam:
        return Icons.assignment_turned_in_rounded;
      case NoticeCategory.event:
        return Icons.event_rounded;
      case NoticeCategory.emergency:
        return Icons.warning_amber_rounded;
      case NoticeCategory.general:
        return Icons.campaign_rounded;
    }
  }
}
