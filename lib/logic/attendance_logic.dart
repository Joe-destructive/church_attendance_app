import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/person.dart';
import '../providers/attendance_provider.dart';

class AttendanceLogic {
  final Person person;
  late String selectedWeek;
  Map<String, bool> activities = {
    'القداس': false,
    'الشموسية': false,
    'مدارس الأحد': false,
  };
  bool isSaving = false;
  
  BuildContext? _context;
  
  AttendanceLogic({required this.person}) {
    selectedWeek = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadExistingAttendance();
  }
  
  void initialize(BuildContext context) {
    _context = context;
  }
  
  void _loadExistingAttendance() {
    if (person.attendance.containsKey(selectedWeek)) {
      activities = Map<String, bool>.from(person.attendance[selectedWeek]!);
      notifyStateChanged();
    }
  }
  
  Future<void> selectWeek() async {
    if (_context == null) return;
    
    final DateTime? picked = await showDatePicker(
      context: _context!,
      initialDate: DateTime.parse(selectedWeek),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      selectedWeek = DateFormat('yyyy-MM-dd').format(picked);
      _loadExistingAttendance();
      notifyStateChanged();
    }
  }
  
  void toggleActivity(String activity, bool value) {
    activities[activity] = value;
    notifyStateChanged();
  }
  
  Future<void> saveAttendance() async {
    if (_context == null) return;
    
    isSaving = true;
    notifyStateChanged();
    
    try {
      await Provider.of<AttendanceProvider>(_context!, listen: false)
          .updateAttendance(person.id, selectedWeek, activities);
      
      _showSuccess('تم حفظ الحضور بنجاح');
      
      await Future.delayed(const Duration(milliseconds: 500));
      _navigateBack();
    } catch (error) {
      _showError('حدث خطأ: $error');
    } finally {
      isSaving = false;
      notifyStateChanged();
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
  
  void _navigateBack() {
    if (_context == null) return;
    Navigator.pop(_context!);
  }
  
  // Callbacks
  Function()? onStateChanged;
  
  void notifyStateChanged() {
    onStateChanged?.call();
  }
}