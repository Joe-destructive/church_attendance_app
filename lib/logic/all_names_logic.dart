import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/person.dart';
import '../providers/attendance_provider.dart';
import '../providers/auth_provider.dart';

class AllNamesLogic {
  BuildContext? _context;
  List<Person> _allPersons = [];
  List<Person> _filteredPersons = [];
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';
  
  void initialize(BuildContext context) {
    _context = context;
    _fetchPersons();
  }
  
  List<Person> get filteredPersons => _filteredPersons;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;
  
  bool get isAdmin {
    if (_context == null) return false;
    return Provider.of<AuthProvider>(_context!, listen: false).isAdmin;
  }
  
  String get currentService {
    if (_context == null) return '';
    return Provider.of<AuthProvider>(_context!, listen: false).currentService ?? '';
  }
  
  bool get canAddPerson {
    if (_context == null) return false;
    final auth = Provider.of<AuthProvider>(_context!, listen: false);
    return auth.isAdmin || auth.canAccessServiceData('all');
  }
  
  Future<void> _fetchPersons() async {
    if (_context == null) return;
    
    try {
      _isLoading = true;
      _hasError = false;
      notifyStateChanged();
      
      final provider = Provider.of<AttendanceProvider>(_context!, listen: false);
      await provider.fetchPersons();
      
      _allPersons = provider.persons;
      _applyServiceFilter();
      
      _isLoading = false;
      _hasError = false;
    } catch (error) {
      _isLoading = false;
      _hasError = true;
      _errorMessage = 'خطأ في تحميل البيانات: $error';
    } finally {
      notifyStateChanged();
    }
  }
  
  void _applyServiceFilter() {
    if (_context == null) return;
    
    final auth = Provider.of<AuthProvider>(_context!, listen: false);
    
    if (auth.isAdmin) {
      _filteredPersons = List.from(_allPersons);
      return;
    }
    
    final currentService = auth.currentService ?? '';
    if (currentService.isEmpty) {
      _filteredPersons = [];
      return;
    }
    
    final serviceFilter = auth.serviceClassGradeFilter;
    if (serviceFilter == null) {
      _filteredPersons = [];
      return;
    }
    
    _filteredPersons = _allPersons.where((person) {
      final personClassGrade = person.classGrade;
      
      if (serviceFilter.contains('|')) {
        final parts = serviceFilter.split('|');
        final filterLevel = parts[0];
        final filterStage = parts[1];
        
        return personClassGrade.startsWith(filterLevel) && 
               personClassGrade.contains(filterStage);
      } else {
        return personClassGrade.startsWith(serviceFilter);
      }
    }).toList();
  }
  
  void refresh() {
    _fetchPersons();
  }
  
  void navigateToAddPerson() {
    if (_context == null) return;
    // Navigation will be handled by screen
    notifyNavigationNeeded?.call(NavigationType.addPerson);
  }
  
  void navigateToProfile(Person person) {
    if (_context == null) return;
    notifyNavigationNeeded?.call(NavigationType.profile, person: person);
  }
  
  // Callbacks
  Function()? onStateChanged;
  Function(NavigationType, {Person? person})? notifyNavigationNeeded;
  
  void notifyStateChanged() {
    onStateChanged?.call();
  }
}

enum NavigationType {
  addPerson,
  profile,
}