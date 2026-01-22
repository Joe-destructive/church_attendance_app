import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';

class HomeLogic {
  BuildContext? _context;
  
  void initialize(BuildContext context) {
    _context = context;
  }
  
  bool get isAdmin {
    if (_context == null) return false;
    return Provider.of<AuthProvider>(_context!, listen: false).isAdmin;
  }
  
  String get currentService {
    if (_context == null) return '';
    return Provider.of<AuthProvider>(_context!, listen: false).currentService ?? '';
  }
  
  String? get serviceClassGradeFilter {
    if (_context == null) return null;
    return Provider.of<AuthProvider>(_context!, listen: false).serviceClassGradeFilter;
  }
  
  bool get canAccessGroupAttendance {
    if (_context == null) return false;
    final auth = Provider.of<AuthProvider>(_context!, listen: false);
    return auth.isAdmin || auth.serviceClassGradeFilter != null;
  }
  
  String getCurrentWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    return DateFormat('yyyy-MM-dd').format(startOfWeek);
  }
  
  void logout() {
    if (_context == null) return;
    Provider.of<AuthProvider>(_context!, listen: false).logout();
  }
  
  // Navigation callbacks
  Function()? onAllNamesPressed;
  Function()? onGroupAttendancePressed;
  Function()? onGroupDataPressed;
  Function()? onAddPersonPressed;
  
  void notifyAllNames() => onAllNamesPressed?.call();
  void notifyGroupAttendance() => onGroupAttendancePressed?.call();
  void notifyGroupData() => onGroupDataPressed?.call();
  void notifyAddPerson() => onAddPersonPressed?.call();
}