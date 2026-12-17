// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ClassTrack';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get login => 'Login';

  @override
  String get or => 'or';

  @override
  String get createNewAccount => 'Create New Account';

  @override
  String get chooseYourRole => 'Choose Your Role';

  @override
  String get selectHowToUseApp => 'Select how you want to use the app';

  @override
  String get teacher => 'Teacher';

  @override
  String get student => 'Student';

  @override
  String get myClasses => 'My Classes';

  @override
  String get manageYourClasses => 'Manage your classes';

  @override
  String get attendanceHistory => 'Attendance History';

  @override
  String get viewPastSessions => 'View past sessions';

  @override
  String get quizResults => 'Quiz Results';

  @override
  String get createNewClass => 'Create New Class';

  @override
  String get className => 'Class Name';

  @override
  String get semester => 'Semester';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get createClass => 'Create Class';

  @override
  String get joinClass => 'Join a Class';

  @override
  String get joinCode => 'Join Code';

  @override
  String get join => 'Join';

  @override
  String get startAttendance => 'Start New Attendance';

  @override
  String get punchIn => 'Punch In';

  @override
  String get attendanceRecorded => 'Attendance Recorded!';

  @override
  String get attendanceRejected => 'Attendance Rejected';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get quizSession => 'Quiz Session';

  @override
  String get quizSubmitted => 'Quiz Submitted!';

  @override
  String get next => 'Next';

  @override
  String get home => 'Home';

  @override
  String get classes => 'Classes';

  @override
  String get history => 'History';

  @override
  String get profile => 'Profile';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Try Again';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get goodMorning => 'Good Morning';

  @override
  String get goodAfternoon => 'Good Afternoon';

  @override
  String get goodEvening => 'Good Evening';

  @override
  String get pleaseLoginFirst => 'Please login first.';

  @override
  String get startAttendanceSubtitle => 'Start a new attendance session';

  @override
  String get quizResultsSubtitle => 'View quiz results';

  @override
  String get doctorPrefix => 'Dr.';

  @override
  String get myProfile => 'My Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get unableToLoadProfile => 'Unable to load profile';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get academicInformation => 'Academic Information';

  @override
  String get myCourses => 'My Courses';

  @override
  String get noCoursesAvailable => 'No courses available';

  @override
  String get notProvided => 'Not provided';

  @override
  String get fullName => 'Full Name';

  @override
  String get enterFullName => 'Please enter your full name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get enterPhone => 'Please enter your phone number';

  @override
  String get enterValidPhone => 'Please enter a valid phone number';

  @override
  String get department => 'Department';

  @override
  String get enterDepartment => 'Please enter your department';

  @override
  String get selectGender => 'Select Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get coursesYouTeach => 'Courses You Teach';

  @override
  String get courseHint => 'Enter course name';

  @override
  String get addAtLeastOneCourse => 'Please add at least one course';

  @override
  String get fieldsLockedHint => 'These fields cannot be edited';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get universityId => 'University ID';

  @override
  String get code => 'Code';

  @override
  String get gender => 'Gender';

  @override
  String get teacherLabel => 'Teacher';

  @override
  String get teacherAccount => 'Teacher Account';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get updateFailed => 'Failed to update profile';

  @override
  String get viewYourEnrolledClasses => 'View your enrolled classes';

  @override
  String get upcomingQuiz => 'Upcoming Quiz';

  @override
  String get checkYourQuizSchedule => 'Check your quiz schedule';

  @override
  String get yourEnrolledClasses => 'Your Enrolled Classes';

  @override
  String get allCoursesInOnePlace => 'All your courses in one place.';

  @override
  String get joinNewClass => 'Join New Class';

  @override
  String get noClassesYet => 'No Classes Yet';

  @override
  String get haveNotJoinedClasses => 'You have not joined any classes yet.';

  @override
  String get joinUsingCode =>
      'Join a class using the code provided by your instructor.';

  @override
  String get teacherName => 'Teacher';

  @override
  String get sessions => 'Sessions';

  @override
  String get classDetails => 'Class Details';

  @override
  String get instructor => 'Instructor';

  @override
  String get aboutThisClass => 'About this class';

  @override
  String get availableQuizzes => 'Available Quizzes';

  @override
  String get attendance => 'Attendance';

  @override
  String get myAttendance => 'My Attendance';

  @override
  String get noSessionsYet => 'No sessions yet';

  @override
  String attendedSessions(int attended, int total) {
    return 'You attended $attended of $total sessions';
  }

  @override
  String get present => 'Present';

  @override
  String get absent => 'Absent';

  @override
  String get enterClassCode => 'Enter Class Code';

  @override
  String get toJoinTheClass => 'Enter the code to join the class';

  @override
  String get classCodeHint => 'e.g. NCTU-8429';

  @override
  String get enterClassCodeRequired => 'Please enter the class code';

  @override
  String get studentCode => 'Student Code';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signOutFailed => 'Sign out failed. Please try again.';

  @override
  String get signOutConfirmation => 'Are you sure you want to sign out?';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get noDataAvailable => 'No data available';
}
