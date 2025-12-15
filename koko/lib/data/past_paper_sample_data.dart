import '../models/past_paper_model.dart';

class PastPapersData {
  static List<PastPaper> getSamplePapers() {
    return [
      PastPaper(
        id: 'pp1',
        title: 'Data Structures and Algorithms - Final Exam',
        courseCode: 'CS201',
        courseName: 'Data Structures and Algorithms',
        semester: 'Fall 2023',
        year: '2023',
        examType: 'final',
        uploadedDate: DateTime.now().subtract(const Duration(days: 10)),
        uploadedBy: 'Ali Ahmed',
        uploadedById: 'user_001',
        downloads: 145,
        department: 'Computer Science',
        tags: ['algorithms', 'data-structures', 'trees', 'graphs'],
        pdfUrl: 'https://example.com/papers/cs201_final_2023.pdf',
      ),
      PastPaper(
        id: 'pp2',
        title: 'Object Oriented Programming - Midterm',
        courseCode: 'CS102',
        courseName: 'Object Oriented Programming',
        semester: 'Spring 2024',
        year: '2024',
        examType: 'midterm',
        uploadedDate: DateTime.now().subtract(const Duration(days: 5)),
        uploadedBy: 'Sara Khan',
        uploadedById: 'user_002',
        downloads: 89,
        department: 'Computer Science',
        tags: ['oop', 'java', 'cpp', 'classes'],
        pdfUrl: 'https://example.com/papers/cs102_midterm_2024.pdf',
      ),
      PastPaper(
        id: 'pp3',
        title: 'Database Systems - Final Exam',
        courseCode: 'CS301',
        courseName: 'Database Systems',
        semester: 'Fall 2023',
        year: '2023',
        examType: 'final',
        uploadedDate: DateTime.now().subtract(const Duration(days: 15)),
        uploadedBy: 'Ahmad Hassan',
        uploadedById: 'user_003',
        downloads: 203,
        department: 'Computer Science',
        tags: ['database', 'sql', 'normalization', 'transactions'],
        pdfUrl: 'https://example.com/papers/cs301_final_2023.pdf',
      ),
      PastPaper(
        id: 'pp4',
        title: 'Circuit Analysis - Midterm',
        courseCode: 'EE101',
        courseName: 'Circuit Analysis',
        semester: 'Spring 2024',
        year: '2024',
        examType: 'midterm',
        uploadedDate: DateTime.now().subtract(const Duration(days: 8)),
        uploadedBy: 'Fatima Malik',
        uploadedById: 'user_005',
        downloads: 67,
        department: 'Electrical Engineering',
        tags: ['circuits', 'ohms-law', 'kirchhoff', 'analysis'],
        pdfUrl: 'https://example.com/papers/ee101_midterm_2024.pdf',
      ),
      PastPaper(
        id: 'pp5',
        title: 'Digital Logic Design - Final Exam',
        courseCode: 'EE201',
        courseName: 'Digital Logic Design',
        semester: 'Fall 2023',
        year: '2023',
        examType: 'final',
        uploadedDate: DateTime.now().subtract(const Duration(days: 20)),
        uploadedBy: 'Usman Ali',
        uploadedById: 'user_004',
        downloads: 178,
        department: 'Electrical Engineering',
        tags: ['digital-logic', 'boolean-algebra', 'flip-flops', 'counters'],
        pdfUrl: 'https://example.com/papers/ee201_final_2023.pdf',
      ),
      PastPaper(
        id: 'pp6',
        title: 'Calculus I - Final Exam',
        courseCode: 'MATH101',
        courseName: 'Calculus I',
        semester: 'Spring 2023',
        year: '2023',
        examType: 'final',
        uploadedDate: DateTime.now().subtract(const Duration(days: 180)),
        uploadedBy: 'Zainab Ahmed',
        uploadedById: 'user_006',
        downloads: 312,
        department: 'Mathematics',
        tags: ['calculus', 'derivatives', 'integrals', 'limits'],
        pdfUrl: 'https://example.com/papers/math101_final_2023.pdf',
      ),
      PastPaper(
        id: 'pp7',
        title: 'Operating Systems - Midterm',
        courseCode: 'CS303',
        courseName: 'Operating Systems',
        semester: 'Fall 2023',
        year: '2023',
        examType: 'midterm',
        uploadedDate: DateTime.now().subtract(const Duration(days: 12)),
        uploadedBy: 'Hassan Raza',
        uploadedById: 'user_007',
        downloads: 95,
        department: 'Computer Science',
        tags: ['os', 'processes', 'threads', 'scheduling'],
        pdfUrl: 'https://example.com/papers/cs303_midterm_2023.pdf',
      ),
      PastPaper(
        id: 'pp8',
        title: 'Computer Networks - Quiz 1',
        courseCode: 'CS401',
        courseName: 'Computer Networks',
        semester: 'Spring 2024',
        year: '2024',
        examType: 'quiz',
        uploadedDate: DateTime.now().subtract(const Duration(days: 3)),
        uploadedBy: 'Ayesha Tariq',
        uploadedById: 'user_008',
        downloads: 43,
        department: 'Computer Science',
        tags: ['networking', 'tcp-ip', 'osi-model', 'protocols'],
        pdfUrl: 'https://example.com/papers/cs401_quiz1_2024.pdf',
      ),
      PastPaper(
        id: 'pp9',
        title: 'Business Communication - Final',
        courseCode: 'BUS101',
        courseName: 'Business Communication',
        semester: 'Fall 2023',
        year: '2023',
        examType: 'final',
        uploadedDate: DateTime.now().subtract(const Duration(days: 25)),
        uploadedBy: 'Bilal Sheikh',
        uploadedById: 'user_009',
        downloads: 134,
        department: 'Business Administration',
        tags: ['communication', 'writing', 'presentation', 'business'],
      ),
      PastPaper(
        id: 'pp10',
        title: 'Physics I - Midterm Exam',
        courseCode: 'PHY101',
        courseName: 'Physics I',
        semester: 'Spring 2024',
        year: '2024',
        examType: 'midterm',
        uploadedDate: DateTime.now().subtract(const Duration(days: 7)),
        uploadedBy: 'Nida Malik',
        uploadedById: 'user_010',
        downloads: 76,
        department: 'Physics',
        tags: ['mechanics', 'kinematics', 'dynamics', 'newton'],
        pdfUrl: 'https://example.com/papers/phy101_midterm_2024.pdf',
      ),
      PastPaper(
        id: 'pp11',
        title: 'Artificial Intelligence - Final',
        courseCode: 'CS501',
        courseName: 'Artificial Intelligence',
        semester: 'Fall 2023',
        year: '2023',
        examType: 'final',
        uploadedDate: DateTime.now().subtract(const Duration(days: 18)),
        uploadedBy: 'Imran Khan',
        uploadedById: 'user_011',
        downloads: 256,
        department: 'Computer Science',
        tags: ['ai', 'machine-learning', 'neural-networks', 'search'],
        pdfUrl: 'https://example.com/papers/cs501_final_2023.pdf',
      ),
      PastPaper(
        id: 'pp12',
        title: 'Software Engineering - Assignment 1',
        courseCode: 'CS302',
        courseName: 'Software Engineering',
        semester: 'Spring 2024',
        year: '2024',
        examType: 'assignment',
        uploadedDate: DateTime.now().subtract(const Duration(hours: 48)),
        uploadedBy: 'Ali Ahmed',
        uploadedById: 'user_001',
        downloads: 28,
        department: 'Computer Science',
        tags: ['software', 'sdlc', 'uml', 'requirements'],
      ),
    ];
  }

  /// Get papers by department
  static List<PastPaper> getPapersByDepartment(String department) {
    final allPapers = getSamplePapers();
    if (department == 'All') return allPapers;
    return allPapers.where((p) => p.department == department).toList();
  }

  /// Get papers by course code
  static List<PastPaper> getPapersByCourse(String courseCode) {
    return getSamplePapers()
        .where((p) => p.courseCode == courseCode)
        .toList();
  }

  /// Get most downloaded papers
  static List<PastPaper> getMostDownloaded({int limit = 5}) {
    final papers = getSamplePapers();
    papers.sort((a, b) => b.downloads.compareTo(a.downloads));
    return papers.take(limit).toList();
  }

  /// Get recent papers
  static List<PastPaper> getRecentPapers({int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return getSamplePapers()
        .where((p) => p.uploadedDate.isAfter(cutoff))
        .toList();
  }
}