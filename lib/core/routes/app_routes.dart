abstract final class AppRoutes {
  static const String SplashScreen = '/splash';
  static const String LoginScreen = '/login';
  static const String roleSelection = '/role';
  static const String Sign_student = '/signstudent';
  static const String Sign_teacher = '/signteach';
  static const String SignOut = '/signout';

  // Home
  static const String teacherHome = '/teacher-home';
  static const String studentHome = '/student-home';
  static const String TeacherProfilePage = '/teacher_profile';

  // Class Management
  static const String myClasses = '/my-classes';
  static const String createClass = '/create-class';
  static const String myClassesDetails = '/my-classes_details';

  // Student Classes
  static const String studentClasses = '/student-classes';
  static const String joinClass = '/join-class';
  static const String studentClassDetails = '/student-class-details';

  // Sessions
  static const String selectClass = '/select-class';
  static const String attendanceHistory = '/attendance-history';
  static const String createQuiz = '/create-quiz';
  static const String ResultQuiz = '/result-quiz';

  // Attendance (teacher)
  static const String startAttendance = '/start-attendance';
  static const String liveSession = '/live-session';
  static const String attendanceResults = '/attendance-results';

  // Student quiz flow
  static const String studentQuizzes = '/student-quizzes';
  static const String quizTake = '/quiz-take';
  static const String quizResult = '/quiz-result';
}