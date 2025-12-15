// lib/data/sample_data.dart
import '../models/RecommendationAnnouncement.dart';

class SampleData {
  // =========================
  // Campus Announcements (for announcements screen)
  // =========================
  static List<Announcement> getAnnouncements() {
    return [
      Announcement(
        id: '1',
        title: 'Mid-Term Examination Schedule Released',
        content:
            'The mid-term examination schedule has been released. Please check your respective department notice boards and the university portal for detailed timings and venues. All exams will be conducted according to COVID-19 SOPs.',
        author: 'Academic Office',
        authorId: 'admin_001',
        category: 'Academic',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(hours: 2)), 
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: true,
        priority: 2,
        department: 'All',
        tags: ['exams', 'schedule', 'academic'],
      ),
      Announcement(
        id: '2',
        title: 'Annual Sports Day - Registration Open',
        content:
            'Registration for the Annual Sports Day is now open! Join us for cricket, football, basketball, and more. Last date to register: November 30th. Contact the sports office for more details.',
        author: 'Sports Committee',
        authorId: 'sports_001',
        category: 'Sports',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: true,
        priority: 1,
        department: 'Sports',
        tags: ['sports', 'event', 'registration'],
      ),
      Announcement(
        id: '3',
        title: 'Guest Lecture on AI and Machine Learning',
        content:
            'Join us for an exciting guest lecture by Dr. Sarah Johnson on "The Future of AI and Machine Learning" on December 15th at 3:00 PM in the Main Auditorium. This is a great opportunity to learn from an industry expert.',
        author: 'Computer Science Department',
        authorId: 'cs_dept_001',
        category: 'Event',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: false,
        priority: 1,
        department: 'Computer Science',
        tags: ['AI', 'lecture', 'technology'],
      ),
      Announcement(
        id: '4',
        title: 'Library Hours Extended During Exams',
        content:
            'The central library will remain open 24/7 during the examination period from December 10th to December 25th. Study rooms are available on a first-come, first-served basis.',
        author: 'Library Administration',
        authorId: 'library_001',
        category: 'General',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: false,
        priority: 0,
        department: 'All',
        tags: ['library', 'exams', 'study'],
      ),
      Announcement(
        id: '5',
        title: 'Emergency Contact Numbers Update',
        content:
            'Please note the updated emergency contact numbers:\nSecurity: +92-300-1234567\nMedical: +92-300-7654321\nCampus Helpline: +92-51-9876543\nSave these numbers for quick access in case of emergencies.',
        author: 'Campus Security',
        authorId: 'security_001',
        category: 'Emergency',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: true,
        priority: 2,
        department: 'All',
        tags: ['emergency', 'safety', 'contact'],
      ),
      Announcement(
        id: '6',
        title: 'Workshop: Resume Building and Interview Skills',
        content:
            'Career Development Center is organizing a workshop on Resume Building and Interview Skills. Date: December 18th, Time: 2:00 PM - 5:00 PM, Venue: Seminar Hall A. Register at the CDC office.',
        author: 'Career Development Center',
        authorId: 'cdc_001',
        category: 'Event',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: false,
        priority: 1,
        department: 'All',
        tags: ['career', 'workshop', 'skills'],
      ),
      Announcement(
        id: '7',
        title: 'Hostel Fee Payment Deadline Extended',
        content:
            'The deadline for hostel fee payment has been extended to December 20th. Please make sure to clear your dues before the new deadline to avoid late fee charges. Payment can be made at the accounts office.',
        author: 'Hostel Administration',
        authorId: 'hostel_001',
        category: 'General',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: false,
        priority: 0,
        department: 'All',
        tags: ['hostel', 'fees', 'payment'],
      ),
      Announcement(
        id: '8',
        title: 'Winter Break Schedule Announced',
        content:
            'Winter break will start from December 26th and classes will resume on January 8th. The campus will remain open but administrative offices will have limited working hours. Have a great break!',
        author: 'Administration',
        authorId: 'admin_002',
        category: 'Academic',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: false,
        priority: 1,
        department: 'All',
        tags: ['break', 'schedule', 'holiday'],
      ),
      Announcement(
        id: '9',
        title: 'Blood Donation Drive',
        content:
            'Join us for a blood donation drive organized by the Medical Society on December 12th at the Student Center from 9 AM to 4 PM. Every donation can save up to three lives. Please bring your ID card.',
        author: 'Medical Society',
        authorId: 'med_society_001',
        category: 'Event',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: false,
        priority: 1,
        department: 'All',
        tags: ['health', 'donation', 'charity'],
      ),
      Announcement(
        id: '10',
        title: 'Photography Competition - Capture Campus Life',
        content:
            'Media Club presents an inter-university photography competition! Theme: "Campus Life". Submit your best shots by December 15th. Exciting prizes for top 3 winners. Entry form available at media club.',
        author: 'Media Club',
        authorId: 'media_club_001',
        category: 'Event',
        // FIX 1: Use required 'createdAt' instead of 'timestamp'
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        // FIX 2: Removed undefined 'imageUrls'
        isPinned: false,
        priority: 0,
        department: 'All',
        tags: ['photography', 'competition', 'arts'],
      ),
    ];
  }

  // =========================
  // Get announcements by category
  // =========================
  static List<Announcement> getAnnouncementsByCategory(String category) {
    final allAnnouncements = getAnnouncements();
    if (category == 'All') return allAnnouncements;
    return allAnnouncements
        .where((announcement) => announcement.category == category)
        .toList();
  }

  // =========================
  // Get pinned announcements
  // =========================
  static List<Announcement> getPinnedAnnouncements() {
    return getAnnouncements()
        .where((announcement) => announcement.isPinned)
        .toList();
  }

  // =========================
  // Get recent announcements (last 24 hours)
  // =========================
  static List<Announcement> getRecentAnnouncements() {
    final now = DateTime.now();
    return getAnnouncements()
        .where((announcement) =>
            // FIX 3: Use 'createdAt' property
            now.difference(announcement.createdAt).inHours <= 24) 
        .toList();
  }

  // =========================
  // Search announcements
  // =========================
  static List<Announcement> searchAnnouncements(String query) {
    if (query.isEmpty) return getAnnouncements();
    
    final lowerQuery = query.toLowerCase();
    return getAnnouncements()
        .where((announcement) =>
            announcement.title.toLowerCase().contains(lowerQuery) ||
            announcement.content.toLowerCase().contains(lowerQuery) ||
            announcement.category.toLowerCase().contains(lowerQuery))
        .toList();
  }
}