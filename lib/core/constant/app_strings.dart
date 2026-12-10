
abstract final class AppStrings {
  AppStrings._();

  // Brand / Splash
  static const String universityName = 'NCTU';
  static const String appName = 'ClassTrack';
  static const String appTagline = 'Smart Attendance & Quiz System';
  static const String betterAttendance = 'Better Attendance';
  static const String brighterFuture = 'A Brighter Future';

  // Authentication
  static const String welcomeBack = 'Welcome Back';
  static const String signInToContinue = 'Sign in to continue';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String login = 'Login';
  static const String or = 'or';
  static const String createNewAccount = 'Create New Account';
  static const String brandFooter = 'NCTU • ClassTrack';
  static const String enterEmail = 'Please enter your email';
  static const String enterValidEmail = 'Enter a valid email';
  static const String enterPassword = 'Please enter your password';
  static const String loginFailed = 'Login failed';
  static const String createAccount = 'Create Account';
  static const String signUpToGetStarted = 'Sign up to get started';
  static const String fullName = 'Full Name';
  static const String phoneNumber = 'Phone Number';
  static const String universityId = 'National ID';
  static const String code = 'Code';
  static const String iAmA = 'I am a';
  static const String alreadyHaveAccount = 'Already have an account?';
  static const String enterFullName = 'Please enter your full name';
  static const String enterPhone = 'Please enter your phone number';
  static const String enterValidPhone = 'Enter a valid phone number';
  static const String enterUniversityId = 'Please enter your university ID';
  static const String enterCode = 'Please enter your code';
  static const String passwordTooShort ='Password must be at least 6 characters';
  static const String signUpFailed = 'Sign up failed';

  // Role Selection
  static const String chooseYourRole = 'Choose Your Role';
  static const String selectHowToUseApp = 'Select how you want to use the app';
  static const String teacher = 'Teacher';
  static const String manageClassesStartSessionsViewResults =
      'Manage classes, start sessions, view results';
  static const String student = 'Student';
  static const String joinClassesPunchInAnswerQuizzes =
      'Join classes, punch in, answer quizzes';

  // Navigation
  static const String home = 'Home';
  static const String classes = 'Classes';
  static const String history = 'History';
  static const String profile = 'Profile';

  // Teacher Dashboard
  static const String goodMorning = 'Good Morning,';
  static const String drAmany = 'Dr. Amany';
  static const String startNewAttendance = 'Start New Attendance';
  static const String chooseModeAndConfigureSession =
      'Choose mode and configure session';
  static const String myClasses = 'My Classes';
  static const String manageYourClasses = 'Manage your classes';
  static const String attendanceHistory = 'Attendance History';
  static const String viewPastSessions = 'View past sessions';
  static const String quizResults = 'Quiz Results';
  static const String checkStudentsPerformance =
      "Check students' performance";
      // Teacher Profile
static const String myProfile = 'My Profile';
static const String personalInformation = 'Personal Information';
static const String academicInformation = 'Academic Information';
static const String myCourses = 'My Courses';
static const String unableToLoadProfile = 'Unable to load profile';
static const String notProvided = 'Not provided';
static const String noCoursesAvailable = 'No courses available';
static const String teacherAccount = 'Teacher Account';
static const String department = 'Department';
static const String gender = 'Gender';
static const String emailAddress = 'Email Address';
static const String teacherLabel = 'Teacher';
static const String doctorPrefix = 'Dr.';
static const String female = 'female';
// Edit Teacher Profile
  static const String editProfile = 'Edit Profile';
  static const String profileUpdated = 'Profile updated successfully';
  static const String updateFailed = 'Could not update your profile';
  static const String fieldsLockedHint = 'Fields with a lock cannot be changed.';

static const String updateProfileFailed = 'Failed to update profile';
static const String selectGender = 'Select Gender';
static const String male = 'Male';
static const String femaleLabel = 'Female';
  static const String enterDepartment = 'Please enter your department';
  static const String coursesYouTeach = 'Courses you teach';
  static const String courseHint = 'e.g. Mobile Programming';
  static const String addAtLeastOneCourse = 'Add at least one course';

  static const String createNewClass = 'Create New Class';
  static const String className = 'Class Name';
  static const String classNameHint = 'Enter class name';
  static const String semester = 'Semester';
  static const String selectSemester = 'Please select a semester';
  static const String noSemestersAvailable = 'No semesters available';
  static const String loadSemestersFailed = 'Could not load semesters';
  static const String descriptionOptional = 'Description (optional)';
  static const String descriptionHint = 'Add a short description';
  static const String createClass = 'Create Class';
  static const String joinCodeWillBeGenerated =
      'A unique join code will be generated and shared with your students.';
  static const String enterClassName = 'Please enter the class name';
  static const String createClassFailed =
      'Could not create the class. Please try again.';
  static const String classCreatedSuccess = 'Class created successfully';
    static const String level = 'Level';
  static const String selectLevel = 'Select level';

  // Class Details (Teacher)
  static const String classDetails = 'Class Details';
  static const String level2Spring2026 = 'Level 2 • Spring 2026';
  static const String joinCode = 'Join Code';
  static const String defaultJoinCode = 'NCTU-7429';
  static const String share = 'Share';
  static const String students = 'Students';
  static const String sessions = 'Sessions';
  static const String drAmanyTeacher = 'Dr. Amany';
  static const String manageStudents = 'Manage Students';
  static const String startAttendance = 'Start Attendance';
  static const String classSettings = 'Class Settings';
    // My Classes
  static const String addClass = 'Add Class';
  static const String noClassesYet = 'No classes yet';
  static const String createFirstClass =
      'Create your first class and share its join code with your students.';
  static const String copy = 'Copy';
  static const String joinCodeCopied = 'Join code copied';
  static const String description = 'Description';

  // Join Class (Student)
  static const String joinAClass = 'Join a Class';
  static const String enterJoinCodeInstructions =
      'Enter the class join code provided by your teacher.';
  static const String join = 'Join';
  static const String noCodeAskTeacher = "Don't have a code? Ask your teacher.";


  // Student Home
  static const String hello = 'Hello,';
  static const String saraAhmed = 'Sara Ahmed';
  static const String activeSessions = 'Active Sessions';
  static const String seeAll = 'See All';
  static const String punchInQuiz = 'Punch-in / Quiz';
  static const String validFor = 'Valid for:';
  static const String dataStructures = 'Data Structures';

  // Student Home - Additional
  static const String upcomingQuiz = 'Upcoming Quiz';
  static const String viewYourEnrolledClasses =
      'View your enrolled classes';
  static const String checkYourQuizSchedule =
      'Check your quiz schedule';
  static const String featureComingSoon =
      'This section will be available soon.';
  static const String studentOnlyPage =
      'This page is available for student accounts only.';


  // Attendance Session (Student)
  static const String attendanceSession = 'Attendance Session';
  static const String punchInMode = 'Punch-In Mode';
  static const String validForTwoMinutes = 'Valid for 2 minutes';
  static const String location = 'Location';
  static const String exampleCoordinates = '30.0444, 31.2357';
  static const String radius = 'Radius';
  static const String fiftyMeters = '50 meters';
  static const String punchIn = 'Punch In';
  static const String locationReminder =
      'Make sure your location is on and you are inside the allowed area.';

  // Attendance Success
  static const String attendanceRecorded = 'Attendance Recorded!';
  static const String youAreMarkedPresent = 'You are marked present';
  static const String distanceFromTeacher = 'Distance from teacher';
  static const String distance23mWithin50m = '23 m (within 50 m)';
  static const String time = 'Time';
  static const String exampleSuccessTime = '09:01:12';
  static const String backToHome = 'Back to Home';

  // Attendance Rejected
  static const String attendanceRejected = 'Attendance Rejected';
  static const String outsideAllowedRadius =
      'You are not within the allowed radius';
  static const String distance183mAllowed50m = '183 m (allowed 50 m)';
  static const String exampleRejectedTime = '09:01:45';
  static const String tryAgain = 'Try Again';

  // Quiz Session
  static const String quizSession = 'Quiz Session';
  static const String questionOf = 'Question 1 of 5';
  static const String exampleQuizTimeRemaining = '01:48';
  static const String oopPurposeQuestion =
      'What is the purpose of object-oriented programming?';
  static const String optionCreateReusableCode = 'To create reusable code';
  static const String optionIncreaseMemoryUsage = 'To increase memory usage';
  static const String optionMakeCodeHarderToRead = 'To make code harder to read';
  static const String optionRemoveNeedForFunctions =
      'To remove the need for functions';
  static const String next = 'Next';

  // Quiz Success
  static const String quizSubmitted = 'Quiz Submitted!';
  static const String scoreOutOfFive = 'Score: 4 / 5';
  static const String exampleSubmissionTime = '09:01:32';
  static const String distance22mWithin50m = '22 m (within 50 m)';

  // Live Session (Teacher)
  static const String liveSession = 'Live Session';
  static const String mobileProgrammingPunchIn =
      'Mobile Programming • Punch-In';
  static const String exampleLiveSessionTimer = '01:12';
  static const String ahmed = 'Ahmed';
  static const String sara = 'Sara';
  static const String mohamed = 'Mohamed';
  static const String ali = 'Ali';
  static const String fatima = 'Fatima';
  static const String present = 'Present';
  static const String pending = 'Pending';
  static const String endSession = 'End Session';
  static const String enterQuizTitle = 'Please enter the quiz title';
  static const String howToAddQuestions = 'How do you want to add questions?';
  static const String writeManually = 'Write them myself';
  static const String writeManuallyHint = 'Add the questions one by one';
  static const String generateWithAi = 'Generate with AI';
  static const String generateWithAiHint = 'AI drafts, you review';
  static const String quizTopic = 'Topic or lecture content';
  static const String quizTopicHint = 'e.g. State management in Flutter: Provider and Bloc';
  static const String questionType = 'Question type';
  static const String typeMcq = 'MCQ';
  static const String typeWritten = 'Written';
  static const String typeMixed = 'Mixed';
  static const String difficulty = 'Difficulty';
  static const String difficultyEasy = 'Easy';
  static const String difficultyMedium = 'Medium';
  static const String difficultyHard = 'Hard';
  static const String numberOfQuestions = 'Number of questions';
  static const String generateQuestions = 'Generate Questions';
  static const String continueLabel = 'Continue';
  static const String generating = 'Generating...';
  static const String reviewQuestions = 'Review & Edit';
  static const String aiReviewHint =
      'Review every question before publishing. AI can make mistakes.';
  static const String modelAnswer = 'Model answer (optional)';
  // Attendance Results (Teacher)
  static const String attendanceResults = 'Attendance Results';
  static const String closed = 'Closed';
  static const String attendance = 'Attendance';
  static const String status = 'Status';
  static const String absent = 'Absent';
  static const String viewFullReport = 'View Full Report';
  static const String createQuiz = 'Create Quiz';
  static const String quizTitle = 'Quiz Title';
  static const String quizDuration = 'Duration';
  static const String minutesShort = 'min';
  static const String question = 'Question';
  static const String questionText = 'Question text';
  static const String option = 'Option';
  static const String markCorrectHint = 'Tap the circle next to the correct answer';
  static const String addQuestion = 'Add Question';
  static const String publishQuiz = 'Publish Quiz';
  static const String quizPublished = 'Quiz published';
  static const String quizPublishFailed = 'Could not publish the quiz';
  // General / reusable UI
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String submit = 'Submit';
  static const String retry = 'Retry';
  static const String loading = 'Loading...';
  static const String somethingWentWrong = 'Something went wrong.';
  static const String noDataAvailable = 'No data available yet.';
  static const String checkInternetConnection =
      'Check your internet connection and try again.';



  // Join Class (Student)


  static const String joinClass = 'Join Class';
  static const String enterClassCode = 'Enter Class Code';
  static const String toJoinTheClass = 'to join the class';
  static const String classCodeHint = 'Class Code';
  static const String enterClassCodeRequired =
      'Please enter the class code';
  static const String joinClassNotConnected =
      'Class code verification will be connected next.';

        static const String chooseQuiz = 'Quiz';
  static const String noQuizzesYet =
      'No quizzes yet. Create a quiz from the class page first.';
  static const String quizzesLoadFailed = 'Could not load the quizzes';
}
