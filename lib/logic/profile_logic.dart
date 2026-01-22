import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/person.dart';
import '../providers/attendance_provider.dart';

class ProfileLogic {
  final Person person;
  
  BuildContext? _context;
  
  ProfileLogic({required this.person});
  
  void initialize(BuildContext context) {
    _context = context;
  }
  
  Map<String, double> get percentages => person.getAttendancePercentage();
  double get overallAttendance => person.overallAttendance;
  
  void navigateToEdit() {
    if (_context == null) return;
    notifyEditRequested?.call(person);
  }
  
  void navigateToAttendance() {
    if (_context == null) return;
    notifyAttendanceRequested?.call(person);
  }
  
  Future<void> deletePerson() async {
    if (_context == null) return;
    
    try {
      await Provider.of<AttendanceProvider>(_context!, listen: false)
          .deletePerson(person.id);
      notifyDeleteSuccess?.call();
    } catch (error) {
      _showError('خطأ في الحذف: $error');
    }
  }
  
  void showDeleteDialog() {
    if (_context == null) return;
    
    showDialog(
      context: _context!,
      builder: (context) => AlertDialog(
        title: const Text('حذف الشخص'),
        content: Text('هل تريد حذف "${person.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await deletePerson();
            },
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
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
  
  // Callbacks
  Function(Person)? notifyEditRequested;
  Function(Person)? notifyAttendanceRequested;
  Function()? notifyDeleteSuccess;
}