import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/person.dart';
import '../providers/attendance_provider.dart';
import '../providers/auth_provider.dart';

class GroupAttendanceLogic {
  final String gradeFilter;
  final String week;
  
  BuildContext? _context;
  Map<String, Map<String, bool>> _attendanceData = {};
  bool _isLoading = true;
  bool _isSaving = false;
  List<Person> _students = [];
  
  GroupAttendanceLogic({
    required this.gradeFilter,
    required this.week,
  });
  
  void initialize(BuildContext context) {
    _context = context;
    _loadStudentsAndAttendance();
  }
  
  Map<String, Map<String, bool>> get attendanceData => _attendanceData;
  List<Person> get students => _students;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  
  String get displayTitle {
    if (gradeFilter.contains('|')) {
      final parts = gradeFilter.split('|');
      if (parts.length == 2) {
        return '${parts[0]} - ${parts[1]}';
      }
    }
    return gradeFilter;
  }
  
  Future<void> _loadStudentsAndAttendance() async {
    if (_context == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      final provider = Provider.of<AttendanceProvider>(_context!, listen: false);
      
      // Get all students
      _students = provider.persons.where((person) {
        if (gradeFilter.contains('|')) {
          return person.classGrade.startsWith(gradeFilter);
        } else {
          return person.classLevel == gradeFilter;
        }
      }).toList();
      
      _students.sort((a, b) => a.name.compareTo(b.name));
      
      // Initialize attendance data structure
      for (final student in _students) {
        _attendanceData[student.id] = {
          'القداس': false,
          'الشموسية': false,
          'مدارس الأحد': false,
        };
      }
      
      // Load existing attendance for this week
      final existingData = await provider.getGroupAttendance(week, gradeFilter);
      
      // Merge existing attendance
      existingData.forEach((studentId, activities) {
        if (_attendanceData.containsKey(studentId)) {
          activities.forEach((activity, attended) {
            if (_attendanceData[studentId]!.containsKey(activity)) {
              _attendanceData[studentId]![activity] = attended;
            }
          });
        }
      });
      
    } catch (error) {
      print('Error loading attendance: $error');
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  void toggleAttendance(String studentId, String activity, bool value) {
    setState(() {
      // Set the clicked checkbox
      _attendanceData[studentId]![activity] = value;
      
      // SMART RULE: If الشموسية is checked, auto-check القداس
      if (activity == 'الشموسية' && value == true) {
        _attendanceData[studentId]!['القداس'] = true;
      }
    });
  }
  
  void toggleAllForActivity(String activity, bool value) {
    setState(() {
      _attendanceData.forEach((studentId, activities) {
        if (activities.containsKey(activity)) {
          activities[activity] = value;
          
          // SMART RULE: If setting الشموسية to true for all, auto-check القداس for all
          if (activity == 'الشموسية' && value == true) {
            activities['القداس'] = true;
          }
        }
      });
    });
  }
  
  Future<void> saveAttendance() async {
    if (_context == null || _students.isEmpty) return;
    
    setState(() => _isSaving = true);
    
    try {
      final provider = Provider.of<AttendanceProvider>(_context!, listen: false);
      
      await provider.updateGroupAttendance(week, gradeFilter, _attendanceData);
      
      _showSuccess('تم حفظ حضور ${_students.length} طالب بنجاح');
    } catch (error) {
      _showError('خطأ في الحفظ: $error');
    } finally {
      setState(() => _isSaving = false);
    }
  }
  
  void _showSuccess(String message) {
    if (_context == null) return;
    
    ScaffoldMessenger.of(_context!).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }
  
  void _showError(String message) {
    if (_context == null) return;
    
    ScaffoldMessenger.of(_context!).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
  
  void navigateBack() {
    if (_context == null) return;
    Navigator.pop(_context!);
  }
  
  // Callbacks
  Function()? onStateChanged;
  
  void setState(void Function() callback) {
    callback();
    notifyStateChanged();
  }
  
  void notifyStateChanged() {
    onStateChanged?.call();
  }
}