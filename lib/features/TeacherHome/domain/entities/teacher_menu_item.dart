enum TeacherMenuId { startAttendance, myClasses, attendanceHistory, quizResults }

class TeacherMenuItem {
  final TeacherMenuId id;
  final String title;
  final String subtitle;

  const TeacherMenuItem({
    required this.id,
    required this.title,
    required this.subtitle,
  });
}