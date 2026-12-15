import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/canteen/canteen_dashboard.dart';
import '../screens/common/role_selection_screen.dart';
import '../screens/faculty/content_management_screen.dart';
import '../screens/faculty/faculty_dashboard.dart';
import '../screens/faculty/manage_events_screen.dart';
import '../screens/faculty/manage_quizzes_screen.dart';
import '../screens/faculty/upload_notes_screen.dart';
import '../screens/faculty/upload_previous_papers_screen.dart';
import '../screens/faculty/upload_video_screen.dart';
import '../screens/student/announcements_screen.dart';
import '../screens/student/campus_events_screen.dart';
import '../screens/student/previous_papers_screen.dart';
import '../screens/student/quiz_center_screen.dart';
import '../screens/student/student_dashboard.dart';
import '../screens/student/study_materials_screen.dart';
import '../screens/student/video_lectures_screen.dart';
import '../utils/constants.dart';

class AppRoutes {
  // Common & Auth Routes
  static const String roleSelection = '/role-selection';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // Student Routes
  static const String studentDashboard = '/student-dashboard';
  static const String studyMaterials = '/study-materials';
  static const String previousPapers = '/previous-papers';
  static const String videoLectures = '/video-lectures';
  static const String quizCenter = '/quiz-center';
  static const String campusEvents = '/campus-events';
  static const String announcements = '/announcements';
  static const String smartCanteen = '/smart-canteen';

  // Faculty Routes
  static const String facultyDashboard = '/faculty-dashboard';
  static const String uploadNotes = '/faculty/upload-notes';
  static const String uploadPreviousPapers = '/faculty/upload-previous-papers';
  static const String uploadVideos = '/faculty/upload-videos';
  static const String manageQuizzes = '/faculty/manage-quizzes';
  static const String manageEvents = '/faculty/manage-events';
  static const String contentManagement = '/faculty/content-management';

  // Canteen Management Routes
  static const String canteenDashboard = '/canteen-dashboard';

  static Map<String, WidgetBuilder> get routes => {
        roleSelection: (_) => const RoleSelectionScreen(),
        login: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final role = args is String ? args : AppConstants.roleStudent;
          return LoginScreen(selectedRole: role);
        },
        register: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final role = args is String ? args : AppConstants.roleStudent;
          return RegisterScreen(selectedRole: role);
        },
        forgotPassword: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final role = args is String ? args : AppConstants.roleStudent;
          return ForgotPasswordScreen(selectedRole: role);
        },
        studentDashboard: (_) => const StudentDashboard(),
        studyMaterials: (_) => const StudyMaterialsScreen(),
        previousPapers: (_) => const PreviousPapersScreen(),
        videoLectures: (_) => const VideoLecturesScreen(),
        quizCenter: (_) => const QuizCenterScreen(),
        campusEvents: (_) => const CampusEventsScreen(),
        announcements: (_) => const AnnouncementsScreen(),
        smartCanteen: (_) => const MenuPage(),
        facultyDashboard: (_) => const FacultyDashboard(),
        uploadNotes: (_) => const UploadNotesScreen(),
        uploadPreviousPapers: (_) => const UploadPreviousPapersScreen(),
        uploadVideos: (_) => const UploadVideoScreen(),
        manageQuizzes: (_) => const ManageQuizzesScreen(),
        manageEvents: (_) => const ManageEventsScreen(),
        contentManagement: (_) => const ContentManagementScreen(),
        canteenDashboard: (_) => const CanteenDashboard(),
      };
}
