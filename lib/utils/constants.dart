import 'package:material_ui/material_ui.dart';

class AppConstants {
  static const String appName = 'Smart Campus Ecosystem';
  static const String appTagline = 'Unified Digital Campus Platform';

  // Roles
  static const String roleStudent = 'student';
  static const String roleFaculty = 'faculty';
  static const String roleCanteen = 'canteen';

  static const List<String> allRoles = [
    roleStudent,
    roleFaculty,
    roleCanteen,
  ];

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String materialsCollection = 'materials';
  static const String previousPapersCollection = 'previous_papers';
  static const String videosCollection = 'videos';
  static const String quizzesCollection = 'quizzes';
  static const String quizResultsCollection = 'quiz_results';
  static const String eventsCollection = 'events';
  static const String eventRegistrationsCollection = 'event_registrations';
  static const String foodItemsCollection = 'food_items';
  static const String ordersCollection = 'orders';
  static const String canteenAnalyticsCollection = 'canteen_analytics';
  static const String announcementsCollection = 'announcements';

  // Academic Subjects
  static const List<String> subjects = [
    'DBMS',
    'Operating Systems',
    'Computer Networks',
    'Java',
    'Python',
    'Data Structures',
  ];

  static const List<String> units = [
    'Unit 1',
    'Unit 2',
    'Unit 3',
    'Unit 4',
    'Unit 5',
  ];

  static const List<String> departments = [
    'Computer Science & Engineering',
    'Information Technology',
    'Electronics & Communication',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
  ];

  static const List<String> academicYears = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
  ];

  static const List<String> eventCategories = [
    'Workshop',
    'Hackathon',
    'Seminar',
    'Placement Drive',
    'Tech Fest',
  ];

  static const List<String> foodCategories = [
    'Snacks',
    'Meals',
    'Beverages',
  ];

  static const List<String> orderStatuses = [
    'Order Received',
    'Preparing',
    'Ready For Pickup',
    'Delivered',
  ];

  static const List<String> materialFileExtensions = [
    'pdf',
    'ppt',
    'pptx',
    'doc',
    'docx',
    'png',
    'jpg',
    'jpeg',
  ];

  static IconData subjectIcon(String subject) {
    switch (subject) {
      case 'DBMS':
        return Icons.storage_rounded;
      case 'Operating Systems':
        return Icons.memory_rounded;
      case 'Computer Networks':
        return Icons.hub_rounded;
      case 'Java':
        return Icons.coffee_rounded;
      case 'Python':
        return Icons.code_rounded;
      case 'Data Structures':
        return Icons.account_tree_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  static Color subjectColor(String subject) {
    switch (subject) {
      case 'DBMS':
        return const Color(0xFF4F46E5);
      case 'Operating Systems':
        return const Color(0xFF0891B2);
      case 'Computer Networks':
        return const Color(0xFF059669);
      case 'Java':
        return const Color(0xFFD97706);
      case 'Python':
        return const Color(0xFF2563EB);
      case 'Data Structures':
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF334155);
    }
  }

  static String roleDisplayName(String role) {
    switch (role) {
      case roleStudent:
        return 'Student';
      case roleFaculty:
        return 'Faculty';
      case roleCanteen:
        return 'Canteen Management';
      default:
        return 'User';
    }
  }
}
