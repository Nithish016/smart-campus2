import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:n/main.dart';
import 'package:n/routes/app_routes.dart';
import 'package:n/screens/auth/forgot_password_screen.dart';
import 'package:n/screens/auth/register_screen.dart';
import 'package:n/screens/faculty/faculty_dashboard.dart';
import 'package:n/screens/student/student_dashboard.dart';
import 'package:n/utils/theme.dart';

void main() {
  testWidgets('RoleSelectionScreen navigates to LoginScreen with email, password & forgot password',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CanteenApp());
    await tester.pumpAndSettle();

    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Faculty'), findsOneWidget);
    expect(find.text('Canteen Management'), findsOneWidget);

    await tester.tap(find.text('Continue as Student'));
    await tester.pumpAndSettle();

    expect(find.text('Student Login'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Faculty'));
    await tester.pumpAndSettle();
    expect(find.text('Faculty Login'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Continue as Canteen Management'),
      200,
    );
    await tester.tap(find.text('Continue as Canteen Management'));
    await tester.pumpAndSettle();
    expect(find.text('Canteen Management Login'), findsOneWidget);
  });

  testWidgets('StudentDashboard has all 6 module cards',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        routes: AppRoutes.routes,
        home: const StudentDashboard(),
      ),
    );
    await tester.pumpAndSettle();

    final mainScrollable = find.byType(Scrollable).first;

    expect(find.text('Student Dashboard'), findsOneWidget);
    expect(find.text('Study Materials'), findsOneWidget);
    expect(find.text('Video Lectures'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Quiz Center'),
      200,
      scrollable: mainScrollable,
    );
    expect(find.text('Quiz Center'), findsOneWidget);
    expect(find.text('Campus Events'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Smart Canteen'),
      200,
      scrollable: mainScrollable,
    );
    expect(find.text('Announcements'), findsOneWidget);
    expect(find.text('Smart Canteen'), findsOneWidget);
  });

  testWidgets('FacultyDashboard renders all 6 cards and navigates to screens',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        routes: AppRoutes.routes,
        home: const FacultyDashboard(),
      ),
    );
    await tester.pumpAndSettle();

    final facultyScrollable = find.byType(Scrollable).first;

    expect(find.text('Faculty Portal'), findsOneWidget);
    expect(find.text('Upload Notes'), findsOneWidget);
    expect(find.text('Upload Previous Papers'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Manage Quizzes'),
      200,
      scrollable: facultyScrollable,
    );
    expect(find.text('Upload Video Lectures'), findsOneWidget);
    expect(find.text('Manage Quizzes'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Content Management'),
      200,
      scrollable: facultyScrollable,
    );
    expect(find.text('Manage Events'), findsOneWidget);
    expect(find.text('Content Management'), findsOneWidget);

    await tester.tap(find.text('Content Management'));
    await tester.pumpAndSettle();
    expect(find.text('Content Management'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
  });

  testWidgets('RegisterScreen renders email, password and confirm password',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        routes: AppRoutes.routes,
        home: const RegisterScreen(selectedRole: 'student'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Student Register'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen renders email and reset link button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        routes: AppRoutes.routes,
        home: const ForgotPasswordScreen(selectedRole: 'student'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Forgot Password'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Reset Link'), findsOneWidget);
  });
}
