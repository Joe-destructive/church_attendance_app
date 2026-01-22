class WeeklyAttendance {
  String id;
  String week;
  String classGrade; // Format: "إبتدائي|مرحلة أ|أولى"
  Map<String, Map<String, bool>> studentAttendance; // studentId -> {activity: attended}
  DateTime createdAt;

  WeeklyAttendance({
    required this.id,
    required this.week,
    required this.classGrade,
    required this.studentAttendance,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'week': week,
      'classGrade': classGrade,
      'studentAttendance': studentAttendance,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static WeeklyAttendance fromMap(String id, Map<String, dynamic> map) {
    return WeeklyAttendance(
      id: id,
      week: map['week'] ?? '',
      classGrade: map['classGrade'] ?? '',
      studentAttendance: Map<String, Map<String, bool>>.from(map['studentAttendance'] ?? {}),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}