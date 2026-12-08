enum AppLanguage { en, bn }

class AppStrings {
  final AppLanguage language;

  AppStrings(this.language);

  bool get isBn => language == AppLanguage.bn;

  String get appTitle => isBn ? 'নোটিশ বোর্ড' : 'NoticeBoard';
  String get appSubtitle => isBn ? 'শিক্ষার্থীদের জন্য তাত্ক্ষণিক ঘোষণা' : 'Instant announcements for students';
  String get searchPlaceholder => isBn ? 'শিরোনাম বা বিষয়বস্তু খুঁজুন...' : 'Search title or content...';
  String get unreadFilter => isBn ? 'অপঠিত' : 'Unread';
  String get allFilter => isBn ? 'সব' : 'All';
  String get pinnedSection => isBn ? 'পিন করা নোটিশ' : 'Pinned Notices';
  String get recentSection => isBn ? 'সাম্প্রতিক ঘোষণা' : 'Recent Announcements';
  String get markAllRead => isBn ? 'সব পঠিত চিহ্নিত করুন' : 'Mark all read';
  String get noNoticesFound => isBn ? 'কোনো নোটিশ পাওয়া যায়নি' : 'No notices found';
  String get noNoticesSubtitle => isBn ? 'অন্য ফিল্টার বা অনুসন্ধান শব্দ ব্যবহার করে চেষ্টা করুন।' : 'Try applying different filters or search terms.';
  String get allCaughtUpTitle => isBn ? 'আপনি সব নোটিশ পড়ে ফেলেছেন!' : "You're all caught up";
  String get allCaughtUpSubtitle => isBn ? 'এই মুহূর্তে আপনার কোনো অপঠিত নোটিশ নেই।' : 'There are no unread notices at the moment.';
  String get errorTitle => isBn ? 'নোটিশ লোড করতে ব্যর্থ হয়েছে' : 'Failed to load notices';
  String get retry => isBn ? 'পুনরায় চেষ্টা করুন' : 'Retry';
  String get postedBy => isBn ? 'প্রকাশক' : 'Posted by';
  String get markAsRead => isBn ? 'পঠিত চিহ্নিত করুন' : 'Mark as read';
  String get markAsUnread => isBn ? 'অপঠিত চিহ্নিত করুন' : 'Mark as unread';
  String get pin => isBn ? 'পিন করুন' : 'Pin';
  String get unpin => isBn ? 'আনপিন করুন' : 'Unpin';
  String get attachment => isBn ? 'সংযুক্তি' : 'Attachment';
  String get simulateErrorToggle => isBn ? 'সেভ ত্রুটি সিমুলেট' : 'Simulate Save Error';
  String get offlineMode => isBn ? 'অফলাইন মোড (ক্যাশেড ডাটা)' : 'Offline Mode (Cached Data)';
  String get clearFilters => isBn ? 'ফিল্টার রিসেট' : 'Reset Filters';
  String get swipeToMarkRead => isBn ? 'পঠিত হিসেবে চিহ্নিত হয়েছে' : 'Marked as read';
  String get swipeToMarkUnread => isBn ? 'অপঠিত হিসেবে চিহ্নিত হয়েছে' : 'Marked as unread';
  String get undo => isBn ? 'পূর্বাবস্থায় ফেরত' : 'Undo';

  String formatUnread(int count) {
    if (isBn) {
      final bnNumbers = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
      final countStr = count.toString().split('').map((d) => bnNumbers[int.parse(d)]).join();
      return '$countStr টি অপঠিত';
    }
    return '$count unread';
  }

  String formatTotal(int count) {
    if (isBn) {
      final bnNumbers = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
      final countStr = count.toString().split('').map((d) => bnNumbers[int.parse(d)]).join();
      return 'মোট $countStrটি নোটিশ';
    }
    return '$count total notices';
  }

  String formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (isBn) {
      if (difference.inMinutes < 1) return 'এইমাত্র';
      if (difference.inMinutes < 60) {
        return '${_toBnNum(difference.inMinutes)} মিনিট আগে';
      }
      if (difference.inHours < 24) {
        return '${_toBnNum(difference.inHours)} ঘণ্টা আগে';
      }
      if (difference.inDays < 7) {
        return '${_toBnNum(difference.inDays)} দিন আগে';
      }
      return '${_toBnNum(dateTime.day)}/${_toBnNum(dateTime.month)}/${_toBnNum(dateTime.year)}';
    } else {
      if (difference.inMinutes < 1) return 'Just now';
      if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      }
      if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      }
      if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      }
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  String _toBnNum(int number) {
    final bnNumbers = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    return number.toString().split('').map((d) => bnNumbers[int.parse(d)]).join();
  }
}
