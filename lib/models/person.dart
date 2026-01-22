class Person {
  String id;
  String name;
  DateTime birthDate;
  String phone;
  String fatherConfession;
  String fatherConfessionPhone;
  String classGrade;
  Map<String, Map<String, bool>> attendance;
  DateTime createdAt;
  
  Person({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.phone,
    required this.fatherConfession,
    this.fatherConfessionPhone = '',
    required this.classGrade,
    Map<String, Map<String, bool>>? attendance,
    DateTime? createdAt,
  }) : attendance = attendance ?? {},
       createdAt = createdAt ?? DateTime.now();
  
  int get age {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    
    if (now.month > birthDate.month || 
        (now.month == birthDate.month && now.day >= birthDate.day)) {
      return age;
    } else {
      return age - 1;
    }
  }
  
  List<String> get classParts => classGrade.split('|');
  String get classLevel => classParts.isNotEmpty ? classParts[0] : '';
  String get classStage => classParts.length > 1 ? classParts[1] : '';
  String get classYear => classParts.length > 2 ? classParts[2] : '';
  
  Map<String, double> getAttendancePercentage() {
    Map<String, int> activityCount = {
      'القداس': 0,
      'الشموسية': 0,
      'مدارس الأحد': 0,
    };
    
    int totalWeeks = attendance.length;
    if (totalWeeks == 0) return {
      'القداس': 0.0,
      'الشموسية': 0.0,
      'مدارس الأحد': 0.0
    };
    
    attendance.forEach((week, activities) {
      activities.forEach((activity, attended) {
        if (attended && activityCount.containsKey(activity)) {
          activityCount[activity] = activityCount[activity]! + 1;
        }
      });
    });
    
    return {
      'القداس': (activityCount['القداس']! / totalWeeks) * 100,
      'الشموسية': (activityCount['الشموسية']! / totalWeeks) * 100,
      'مدارس الأحد': (activityCount['مدارس الأحد']! / totalWeeks) * 100,
    };
  }
  
  double get overallAttendance {
    final percentages = getAttendancePercentage();
    final values = percentages.values.toList();
    if (values.isEmpty) return 0.0;
    return values.reduce((a, b) => a + b) / values.length;
  }
  
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'birthDate': birthDate.toIso8601String(),
      'phone': phone,
      'fatherConfession': fatherConfession,
      'fatherConfessionPhone': fatherConfessionPhone,
      'classGrade': classGrade,
      'attendance': attendance,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  static Person fromMap(String id, Map<String, dynamic> map) {
    // SAFE ATTENDANCE CONVERSION
    Map<String, Map<String, bool>> attendance = {};
    
    final attendanceData = map['attendance'];
    if (attendanceData != null && attendanceData is Map) {
      attendanceData.forEach((weekKey, weekData) {
        if (weekData is Map) {
          Map<String, bool> weekAttendance = {};
          weekData.forEach((activityKey, attended) {
            if (attended is bool) {
              weekAttendance[activityKey.toString()] = attended;
            } else if (attended is bool?) {
              weekAttendance[activityKey.toString()] = attended ?? false;
            } else if (attended is String) {
              weekAttendance[activityKey.toString()] = attended.toLowerCase() == 'true';
            } else if (attended is int) {
              weekAttendance[activityKey.toString()] = attended == 1;
            }
          });
          if (weekAttendance.isNotEmpty) {
            attendance[weekKey.toString()] = weekAttendance;
          }
        }
      });
    }
    
    return Person(
      id: id,
      name: map['name']?.toString() ?? '',
      birthDate: DateTime.parse(map['birthDate']?.toString() ?? DateTime.now().toIso8601String()),
      phone: map['phone']?.toString() ?? '',
      fatherConfession: map['fatherConfession']?.toString() ?? '',
      fatherConfessionPhone: map['fatherConfessionPhone']?.toString() ?? '',
      classGrade: map['classGrade']?.toString() ?? '',
      attendance: attendance,
      createdAt: DateTime.parse(map['createdAt']?.toString() ?? DateTime.now().toIso8601String()),
    );
  }
}