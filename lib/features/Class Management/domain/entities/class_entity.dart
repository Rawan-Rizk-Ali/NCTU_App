class ClassEntity {
  final String id;
  final String name;
  final String level;
  final String description;
  final String joinCode;
  final String teacherId;
  final String teacherName;
  final int studentsCount;
  final int sessionsCount;
  final DateTime? createdAt;

  const ClassEntity({
    required this.id,
    required this.name,
    required this.level,
    required this.description,
    required this.joinCode,
    required this.teacherId,
    this.teacherName = '',
    this.studentsCount = 0,
    this.sessionsCount = 0,
    this.createdAt,
  });
}