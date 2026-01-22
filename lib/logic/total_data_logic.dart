import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../models/person.dart';
import '../models/class_hierarchy.dart' as class_hierarchy;
import '../providers/attendance_provider.dart';
import '../providers/auth_provider.dart';

class TotalDataLogic {
  BuildContext? _context;
  
  String selectedLevel = '';
  String selectedStage = '';
  String selectedWeek = '';
  String searchQuery = '';
  bool sortByName = true;
  bool sortAscending = true;
  
  List<Person> _filteredPersons = [];
  
  void initialize(BuildContext context) {
    _context = context;
    selectedWeek = getCurrentWeek();  // FIXED: Removed underscore
  }
  
  List<Person> get filteredPersons => _filteredPersons;
  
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
  
  String get screenTitle {
    if (_context == null) return '';
    final auth = Provider.of<AuthProvider>(_context!, listen: false);
    return auth.isAdmin ? 'بيانات جميع الطلاب' : 'بيانات خدمة ${auth.currentService}';
  }
  
  bool get canFilterByLevel => isAdmin;
  bool get canFilterByStage => currentService.contains('إبتدائي');
  
  List<String> get levels => class_hierarchy.ClassHierarchy.levels;
  List<String> get stages => class_hierarchy.ClassHierarchy.getStages('إبتدائي');
  
  // FIXED: Made public (removed underscore)
  String getCurrentWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    return DateFormat('yyyy-MM-dd').format(startOfWeek);
  }
  
  void applyFilters(List<Person> allPersons) {
    if (_context == null) return;
    
    final auth = Provider.of<AuthProvider>(_context!, listen: false);
    List<Person> filtered = allPersons;

    // Apply service filter for non-admins
    if (!auth.isAdmin && auth.currentService != null) {
      final service = auth.currentService!;
      
      if (service == 'إعدادي') {
        filtered = filtered.where((person) => person.classLevel == 'إعدادي').toList();
      } else if (service == 'ثانوي') {
        filtered = filtered.where((person) => person.classLevel == 'ثانوي').toList();
      } else if (service == 'شباب') {
        filtered = filtered.where((person) => person.classLevel == 'شباب').toList();
      } else if (service.contains('إبتدائي')) {
        filtered = filtered.where((person) => 
            person.classGrade.startsWith(service)).toList();
      }
    }

    // Additional UI filters
    if (selectedLevel.isNotEmpty) {
      filtered = filtered.where((person) => person.classLevel == selectedLevel).toList();
    }

    if (selectedLevel == 'إبتدائي' && selectedStage.isNotEmpty) {
      filtered = filtered.where((person) => person.classStage == selectedStage).toList();
    }

    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((person) =>
          person.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          person.phone.contains(searchQuery) ||
          person.fatherConfession.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }

    filtered.sort((a, b) {
      if (sortByName) {
        return sortAscending ? a.name.compareTo(b.name) : b.name.compareTo(a.name);
      } else {
        return sortAscending ? a.birthDate.compareTo(b.birthDate) : b.birthDate.compareTo(a.birthDate);
      }
    });
    
    _filteredPersons = filtered;
    notifyStateChanged();
  }
  
  String getCurrentGradeFilter() {
    if (selectedLevel.isEmpty) return '';
    if (selectedLevel == 'إبتدائي' && selectedStage.isNotEmpty) {
      return '$selectedLevel|$selectedStage';
    }
    return selectedLevel;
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
      notifyStateChanged();
    }
  }
  
  Future<void> exportToCSV() async {
    if (_context == null || _filteredPersons.isEmpty) return;
    
    try {
      final csvData = StringBuffer();
      csvData.write('\uFEFF');
      csvData.writeln('الاسم,العمر,رقم الموبايل,أب الاعتراف,الصف,تاريخ الميلاد,تاريخ التسجيل');
      
      for (final person in _filteredPersons) {
        csvData.writeln('"${person.name}",'
            '${person.age},'
            '"${person.phone}",'
            '"${person.fatherConfession}",'
            '"${person.classGrade}",'
            '"${DateFormat('yyyy-MM-dd').format(person.birthDate)}",'
            '"${DateFormat('yyyy-MM-dd').format(person.createdAt)}"');
      }

      Directory directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Documents');
        if (!await directory.exists()) {
          await directory.create(recursive: true);
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      final gradeName = selectedLevel.isNotEmpty ? selectedLevel : 'all';
      final year = DateFormat('yyyy').format(DateTime.now());
      final fileName = '${gradeName}_$year.csv';
      final file = File('${directory.path}/$fileName');
      
      await file.writeAsString(csvData.toString(), encoding: utf8);
      
      _showSuccess('تم حفظ الملف بنجاح: $fileName');
    } catch (e) {
      _showError('خطأ في التصدير: ${e.toString()}');
    }
  }
  
  void setLevel(String? level) {
    selectedLevel = level ?? '';
    selectedStage = '';
    notifyStateChanged();
  }
  
  void setStage(String? stage) {
    selectedStage = stage ?? '';
    notifyStateChanged();
  }
  
  void setSearchQuery(String query) {
    searchQuery = query;
    notifyStateChanged();
  }
  
  void toggleSort() {
    sortByName = !sortByName;
    notifyStateChanged();
  }
  
  void toggleOrder() {
    sortAscending = !sortAscending;
    notifyStateChanged();
  }
  
  void clearFilters() {
    selectedLevel = '';
    selectedStage = '';
    searchQuery = '';
    notifyStateChanged();
  }
  
  void navigateToGroupAttendance() {
    if (_context == null) return;
    
    final gradeFilter = isAdmin 
        ? getCurrentGradeFilter()
        : currentService;
    
    if (gradeFilter.isNotEmpty && _filteredPersons.isNotEmpty) {
      notifyGroupAttendance?.call(gradeFilter, selectedWeek);
    }
  }
  
  void _showSuccess(String message) {
    if (_context == null) return;
    
    ScaffoldMessenger.of(_context!).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 5),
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
  Function()? onStateChanged;
  Function(String, String)? notifyGroupAttendance;
  
  void notifyStateChanged() {
    onStateChanged?.call();
  }
}