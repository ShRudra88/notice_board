import '../domain/notice.dart';
import '../domain/notice_category.dart';

List<Notice> getMockNotices() {
  final now = DateTime.now();

  return [
    Notice(
      id: 'notice-001',
      titleEn: 'URGENT: Campus Weather & Class Cancellation Notice',
      titleBn: 'জরুরি: ক্যাম্পাস আবহাওয়া এবং ক্লাস বাতিলের নোটিশ',
      contentEn:
          'Due to heavy rainfall and severe waterlogging around the campus perimeter, all physical classes for today (Afternoon shift onwards) stand suspended. Online sessions will resume tomorrow as per standard schedule. Stay safe indoors.',
      contentBn:
          'ক্যাম্পাস সংলগ্ন এলাকায় ভারী বর্ষণ ও জলাবদ্ধতার কারণে আজকের সমস্ত ফিজিক্যাল ক্লাস (বিকাল শিফট থেকে) স্থগিত করা হলো। কাল সকাল থেকে নির্ধারিত সময়সূচী অনুযায়ী অনলাইন ক্লাস অনুষ্ঠিত হবে। সবাই নিরাপদে থাকুন।',
      category: NoticeCategory.emergency,
      postedAt: now.subtract(const Duration(minutes: 25)),
      authorEn: 'Office of the Registrar',
      authorBn: 'রেজিস্ট্রার কার্যালয়',
      isRead: false,
      isPinned: true,
      attachmentName: 'Emergency_Notice_Weather.pdf',
      attachmentUrl: 'https://example.com/notices/weather_notice.pdf',
    ),
    Notice(
      id: 'notice-002',
      titleEn: 'Mid-Term Final Examination Routine Spring 2025 Published',
      titleBn: 'স্প্রিং ২০২৫ মিড-টার্ম ফাইনাল পরীক্ষার রুটিন প্রকাশিত',
      contentEn:
          'The official examination schedule for Mid-Term Spring 2025 has been published. Exams will commence from next Monday. Students are requested to download the routine and verify seating arrangements. Admit cards can be collected from the department office starting tomorrow.',
      contentBn:
          'স্প্রিং ২০২৫ সেমিস্টারের মিড-টার্ম পরীক্ষার সময়সূচী প্রকাশিত হয়েছে। আগামী সোমবার থেকে পরীক্ষা শুরু হবে। শিক্ষার্থীদের সময়সূচী ডাউনলোড করে আসন বিন্যাস নিশ্চিত করার অনুরোধ করা হচ্ছে। আগামীকাল থেকে বিভাগীয় অফিস হতে অ্যাডমিট কার্ড সংগ্রহ করা যাবে।',
      category: NoticeCategory.exam,
      postedAt: now.subtract(const Duration(hours: 2)),
      authorEn: 'Controller of Examinations',
      authorBn: 'পরীক্ষা নিয়ন্ত্রক দপ্তর',
      isRead: false,
      isPinned: true,
      attachmentName: 'MidTerm_Routine_Spring2025.pdf',
      attachmentUrl: 'https://example.com/notices/routine.pdf',
    ),
    Notice(
      id: 'notice-003',
      titleEn: 'Annual Hackathon & Innovation Expo 2025 Registration Open',
      titleBn: 'বার্ষিক হ্যাকাতন ও ইনোভেশন এক্সপো ২০২৫ এর রেজিস্ট্রেশন শুরু',
      contentEn:
          'Get ready for the biggest tech event of the year! Registration for the 48-hour Annual Hackathon is now open. Exciting cash prizes, mentorship from industry leaders, and recruiter networking await. Teams can consist of 3-4 members.',
      contentBn:
          'বছরের সর্ববৃহৎ টেক ইভেন্টের জন্য তৈরি হন! ৪৮ ঘণ্টার বার্ষিক হ্যাকাতনের রেজিস্ট্রেশন এখন উন্মুক্ত। আকর্ষণীয় নগদ পুরস্কার, শিল্প ক্ষেত্রের বিশেষজ্ঞদের মেন্টরশিপ এবং সেরা ক্যারিয়ার সুযোগের সুযোগ থাকছে। দল গঠন: ৩-৪ জন সদস্য।',
      category: NoticeCategory.event,
      postedAt: now.subtract(const Duration(hours: 5)),
      authorEn: 'Computer Club & Innovation Hub',
      authorBn: 'কম্পিউটার ক্লাব ও ইনোভেশন হাব',
      isRead: true,
      isPinned: false,
      attachmentName: 'Hackathon_Guidelines_2025.pdf',
      attachmentUrl: 'https://example.com/notices/hackathon.pdf',
    ),
    Notice(
      id: 'notice-004',
      titleEn: 'Special Makeup Class for CS-301 Algorithms & Data Structures',
      titleBn: 'সিএস-৩০১ অ্যালগরিদম ও ডাটা স্ট্রাকচার কোর্সের বিশেষ মেকআপ ক্লাস',
      contentEn:
          'A special makeup lecture for CS-301 (Algorithms & Data Structures) will be held this Saturday from 10:00 AM to 12:30 PM in Room 402, Academic Building 2. Attendance is mandatory for all Section A & B enrolled students.',
      contentBn:
          'সিএস-৩০১ (অ্যালগরিদম ও ডাটা স্ট্রাকচার) কোর্সের একটি বিশেষ মেকআপ ক্লাস আগামী শনিবার সকাল ১০:০০ টা থেকে ১২:৩০ টা পর্যন্ত একাডেমি ভবন ২-এর ৪০২ নম্বর কক্ষে অনুষ্ঠিত হবে। সেকশন এ এবং বি-এর সকল শিক্ষার্থীর উপস্থিতি বাধ্যতামূলক।',
      category: NoticeCategory.academic,
      postedAt: now.subtract(const Duration(hours: 14)),
      authorEn: 'Dept. of Computer Science & Engineering',
      authorBn: 'কম্পিউটার সায়েন্স অ্যান্ড ইঞ্জিনিয়ারিং বিভাগ',
      isRead: false,
      isPinned: false,
    ),
    Notice(
      id: 'notice-005',
      titleEn: 'Central Library Operating Hours & Book Return Deadline Extended',
      titleBn: 'কেন্দ্রীয় লাইব্রেরির সময়সূচী ও বই ফেরত দেওয়ার সময়সীমা বৃদ্ধি',
      contentEn:
          'In view of the upcoming final examinations, the Central Library will remain open until 10:00 PM on weekdays. Furthermore, the late fee penalty for book returns has been waived until the end of this month.',
      contentBn:
          'আসন্ন চূড়ান্ত পরীক্ষার সুবিধার্থে আগামী সপ্তাহ থেকে কেন্দ্রীয় লাইব্রেরি রাত ১০:০০ টা পর্যন্ত খোলা থাকবে। এছাড়া চলতি মাসের শেষ পর্যন্ত বই ফেরতের বিলম্ব ফি মওকুফ করা হয়েছে।',
      category: NoticeCategory.general,
      postedAt: now.subtract(const Duration(days: 1, hours: 3)),
      authorEn: 'Chief Librarian',
      authorBn: 'প্রধান গ্রন্থাগারিক',
      isRead: true,
      isPinned: false,
      attachmentName: 'Library_Rules_Extended.pdf',
    ),
    Notice(
      id: 'notice-006',
      titleEn: 'Tuition Fee Payment Schedule & Late Waiver Announcement',
      titleBn: 'টিউশন ফি প্রদানের সময়সূচী ও বিলম্ব ফি মওকুফের ঘোষণা',
      contentEn:
          'Students are advised to clear their remaining tuition fees for the current semester by 25th of this month to avoid registration holds for the upcoming trimester. Online portal payment via MFS and Cards is recommended.',
      contentBn:
          'শিক্ষার্থীদের আগামী ২৫ তারিখের মধ্যে বর্তমান সেমিস্টারের বকেয়া টিউশন ফি পরিশোধ করার পরামর্শ দেওয়া হচ্ছে। মোবাইল ব্যাংকিং বা কার্ডের মাধ্যমে অনলাইন পোর্টালে ফি জমা দিন।',
      category: NoticeCategory.academic,
      postedAt: now.subtract(const Duration(days: 2)),
      authorEn: 'Accounts & Finance Division',
      authorBn: 'হিসাব ও অর্থ বিভাগ',
      isRead: true,
      isPinned: false,
    ),
    Notice(
      id: 'notice-007',
      titleEn: 'Inter-Departmental Football Tournament Fixtures Announced',
      titleBn: 'আন্তঃবিভাগীয় ফুটবল টুর্নামেন্টের ফিকশ্চার প্রকাশ',
      contentEn:
          'The annual inter-departmental football tournament kicks off this Thursday at the Central Sports Ground. CSE vs EEE opening match starts at 3:30 PM. All students are invited to cheer for their teams!',
      contentBn:
          'চলতি বছরের আন্তঃবিভাগীয় ফুটবল টুর্নামেন্ট আগামী বৃহস্পতিবার কেন্দ্রীয় খেলার মাঠে শুরু হবে। উদ্বোধনী ম্যাচে মুখোমুখি সিএসই এবং ইইই বিভাগ বিকাল ৩:৩০ টায়। সবাইকে উপস্থিত থাকার আমন্ত্রণ রইল!',
      category: NoticeCategory.event,
      postedAt: now.subtract(const Duration(days: 3)),
      authorEn: 'Sports Committee',
      authorBn: 'ক্রীড়া কমিটি',
      isRead: true,
      isPinned: false,
    ),
  ];
}
