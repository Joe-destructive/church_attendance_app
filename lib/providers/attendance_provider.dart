import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_provider.dart';
import '../models/person.dart';

class AttendanceProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Person> _persons = [];
  List<Person> _filteredPersons = [];
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';
  
  AuthProvider? _authProvider;
  
  List<Person> get persons => _persons;
  List<Person> get filteredPersons => _filteredPersons;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;
  
  StreamSubscription? _subscription;
  
  void setAuthProvider(AuthProvider authProvider) {
    _authProvider = authProvider;
    print('✅ AuthProvider set in AttendanceProvider: ${authProvider.currentService}');
  }
  
  // Get service filter from auth provider
  String? get _serviceFilter {
    if (_authProvider == null) return null;
    if (_authProvider!.isAdmin) return null;
    return _authProvider!.serviceClassGradeFilter;
  }
  
  // Initialize with service filter
  void initializeWithService() {
    print('🔄 Initializing AttendanceProvider with service filter: $_serviceFilter');
    _startRealtimeUpdates();
  }
  
  void _startRealtimeUpdates() {
    _subscription?.cancel();
    
    print('📡 Starting real-time updates with filter: $_serviceFilter');
    
    Query query = _firestore
        .collection('persons')
        .orderBy('createdAt', descending: true);
    
    _subscription = query.snapshots().listen((snapshot) {
      print('📊 Received ${snapshot.docs.length} documents from Firebase');
      
      try {
        _persons = snapshot.docs
            .map((doc) {
              final data = doc.data();
              if (data != null) {
                return Person.fromMap(doc.id, data as Map<String, dynamic>);
              }
              return Person(
                id: doc.id,
                name: 'Unknown',
                birthDate: DateTime.now(),
                phone: '',
                fatherConfession: '',
                classGrade: '',
                attendance: {},
                createdAt: DateTime.now(),
              );
            })
            .toList();
        
        print('👥 Total persons loaded: ${_persons.length}');
        
        // Apply service filter
        _applyServiceFilter();
        
        _hasError = false;
        notifyListeners();
      } catch (error) {
        print('❌ Error processing data: $error');
        _hasError = true;
        _errorMessage = 'خطأ في تحميل البيانات: $error';
        notifyListeners();
      }
    }, onError: (error) {
      print('❌ Firebase error: $error');
      _hasError = true;
      _errorMessage = 'خطأ في الاتصال: $error';
      notifyListeners();
    });
  }
  
  // Apply service-based filtering
  void _applyServiceFilter() {
    if (_authProvider == null) {
      print('❌ AuthProvider is null!');
      _filteredPersons = List.from(_persons);
      return;
    }
    
    if (_authProvider!.isAdmin) {
      // Admin sees all
      _filteredPersons = List.from(_persons);
      print('👑 Admin mode: Showing all ${_filteredPersons.length} persons');
    } else {
      // Service leader - filter by their service
      final currentService = _authProvider!.currentService;
      final serviceFilter = _authProvider!.serviceClassGradeFilter;
      
      print('🔍 Applying filter for service: $currentService');
      print('   Service filter: $serviceFilter');
      
      if (serviceFilter == null) {
        print('❌ Service filter is null!');
        _filteredPersons = [];
        return;
      }
      
      _filteredPersons = _persons.where((person) {
        final personClassGrade = person.classGrade;
        
        print('   Checking person: ${person.name}');
        print('     Class Grade: $personClassGrade');
        
        // Check if person's class grade matches the service filter
        if (serviceFilter.contains('|')) {
          // Filter like "إبتدائي|مرحلة أ"
          final parts = serviceFilter.split('|');
          final filterLevel = parts[0];
          final filterStage = parts[1];
          
          // Person should match both level and stage
          final matches = personClassGrade.startsWith(filterLevel) && 
                         personClassGrade.contains(filterStage);
          
          if (matches) {
            print('     ✅ MATCHES: $serviceFilter');
          } else {
            print('     ❌ NO MATCH');
          }
          return matches;
        } else {
          // Filter like "إعدادي", "ثانوي", "شباب"
          final matches = personClassGrade.startsWith(serviceFilter);
          
          if (matches) {
            print('     ✅ MATCHES: $serviceFilter');
          } else {
            print('     ❌ NO MATCH');
          }
          return matches;
        }
      }).toList();
      
      print('✅ Filtered persons: ${_filteredPersons.length}');
      
      // Log details
      if (_filteredPersons.isEmpty) {
        print('⚠️ No persons match the filter!');
        print('Available persons in database:');
        for (var person in _persons) {
          print('   - ${person.name}: ${person.classGrade}');
        }
      }
    }
  }
  
  Future<void> fetchPersons() async {
    try {
      _isLoading = true;
      _hasError = false;
      notifyListeners();
      
      print('📥 Fetching persons from Firebase...');
      
      final querySnapshot = await _firestore
          .collection('persons')
          .orderBy('createdAt', descending: true)
          .get();
      
      print('📥 Received ${querySnapshot.docs.length} documents');
      
      _persons = querySnapshot.docs
          .map((doc) {
            final data = doc.data();
            if (data != null) {
              return Person.fromMap(doc.id, data as Map<String, dynamic>);
            }
            return Person(
              id: doc.id,
              name: 'Unknown',
              birthDate: DateTime.now(),
              phone: '',
              fatherConfession: '',
              classGrade: '',
              attendance: {},
              createdAt: DateTime.now(),
            );
          })
          .toList();
      
      print('👥 Total persons fetched: ${_persons.length}');
      
      // Apply service filter
      _applyServiceFilter();
      
      _hasError = false;
    } catch (error) {
      print('❌ Error fetching persons: $error');
      _hasError = true;
      _errorMessage = 'خطأ في تحميل البيانات: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> addPerson(Person person, {AuthProvider? authProvider}) async {
    try {
      final currentAuthProvider = authProvider ?? _authProvider;
      if (currentAuthProvider != null && 
          !currentAuthProvider.isAdmin && 
          !currentAuthProvider.canAccessClassGrade(person.classGrade)) {
        throw Exception('غير مصرح لك بإضافة طالب لهذه الخدمة');
      }
      
      print('➕ Adding person: ${person.name} (${person.classGrade})');
      
      final docRef = await _firestore.collection('persons').add(person.toMap());
      person.id = docRef.id;
      
      print('✅ Person added with ID: ${person.id}');
      
      // Person will appear in real-time updates
      
    } catch (error) {
      print('❌ Error adding person: $error');
      rethrow;
    }
  }
  
  Future<void> updateAttendance(String personId, String week, Map<String, bool> activities, 
                                {AuthProvider? authProvider}) async {
    try {
      final person = _persons.firstWhere((p) => p.id == personId, orElse: () => _persons[0]);
      final currentAuthProvider = authProvider ?? _authProvider;
      
      if (currentAuthProvider != null && 
          !currentAuthProvider.isAdmin && 
          !currentAuthProvider.canAccessClassGrade(person.classGrade)) {
        throw Exception('غير مصرح لك بتحديث حضور لهذا الطالب');
      }
      
      await _firestore.collection('persons').doc(personId).update({
        'attendance.$week': activities,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      
      print('✅ Attendance updated for ${person.name}');
    } catch (error) {
      print('❌ Error updating attendance: $error');
      rethrow;
    }
  }
  
  Future<void> deletePerson(String personId, {AuthProvider? authProvider}) async {
    try {
      final person = _persons.firstWhere((p) => p.id == personId, orElse: () => _persons[0]);
      final currentAuthProvider = authProvider ?? _authProvider;
      
      if (currentAuthProvider != null && 
          !currentAuthProvider.isAdmin && 
          !currentAuthProvider.canAccessClassGrade(person.classGrade)) {
        throw Exception('غير مصرح لك بحذف طالب من هذه الخدمة');
      }
      
      await _firestore.collection('persons').doc(personId).delete();
      
      _persons.removeWhere((person) => person.id == personId);
      _filteredPersons.removeWhere((person) => person.id == personId);
      notifyListeners();
      
      print('✅ Person deleted: ${person.name}');
    } catch (error) {
      print('❌ Error deleting person: $error');
      rethrow;
    }
  }
  
  Future<void> updatePerson(String personId, Person updatedPerson, 
                            {AuthProvider? authProvider}) async {
    try {
      final currentAuthProvider = authProvider ?? _authProvider;
      if (currentAuthProvider != null && 
          !currentAuthProvider.isAdmin && 
          !currentAuthProvider.canAccessClassGrade(updatedPerson.classGrade)) {
        throw Exception('غير مصرح لك بتحديث طالب من هذه الخدمة');
      }
      
      await _firestore.collection('persons').doc(personId).update(updatedPerson.toMap());
      
      final index = _persons.indexWhere((person) => person.id == personId);
      if (index != -1) {
        _persons[index] = updatedPerson;
        
        final filteredIndex = _filteredPersons.indexWhere((person) => person.id == personId);
        if (filteredIndex != -1) {
          _filteredPersons[filteredIndex] = updatedPerson;
        }
        
        notifyListeners();
      }
      
      print('✅ Person updated: ${updatedPerson.name}');
    } catch (error) {
      print('❌ Error updating person: $error');
      rethrow;
    }
  }
  
  // ================== GROUP ATTENDANCE METHODS ==================
  
  Future<void> updateGroupAttendance(
    String week, 
    String classGrade, 
    Map<String, Map<String, bool>> attendanceData,
    {AuthProvider? authProvider}
  ) async {
    try {
      final currentAuthProvider = authProvider ?? _authProvider;
      if (currentAuthProvider != null && 
          !currentAuthProvider.isAdmin && 
          !currentAuthProvider.canAccessClassGrade(classGrade)) {
        throw Exception('غير مصرح لك بتسجيل حضور لهذه الخدمة');
      }
      
      print('📝 Updating group attendance for: $classGrade, Week: $week');
      
      final query = await _firestore
          .collection('weekly_attendance')
          .where('week', isEqualTo: week)
          .where('classGrade', isEqualTo: classGrade)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        await _firestore
            .collection('weekly_attendance')
            .doc(query.docs.first.id)
            .update({
          'studentAttendance': attendanceData,
          'updatedAt': DateTime.now().toIso8601String(),
        });
        print('✅ Updated existing group attendance');
      } else {
        await _firestore.collection('weekly_attendance').add({
          'week': week,
          'classGrade': classGrade,
          'studentAttendance': attendanceData,
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        });
        print('✅ Created new group attendance');
      }

      final batch = _firestore.batch();
      
      for (final entry in attendanceData.entries) {
        final studentId = entry.key;
        final activities = entry.value;
        
        final studentRef = _firestore.collection('persons').doc(studentId);
        batch.update(studentRef, {
          'attendance.$week': activities,
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
      
      await batch.commit();
      print('✅ Updated ${attendanceData.length} student records');
      
    } catch (error) {
      print('❌ Error updating group attendance: $error');
      rethrow;
    }
  }

  Future<Map<String, Map<String, bool>>> getGroupAttendance(
    String week, 
    String classGrade,
    {AuthProvider? authProvider}
  ) async {
    try {
      final currentAuthProvider = authProvider ?? _authProvider;
      if (currentAuthProvider != null && 
          !currentAuthProvider.isAdmin && 
          !currentAuthProvider.canAccessClassGrade(classGrade)) {
        throw Exception('غير مصرح لك بالوصول إلى حضور هذه الخدمة');
      }
      
      final query = await _firestore
          .collection('weekly_attendance')
          .where('week', isEqualTo: week)
          .where('classGrade', isEqualTo: classGrade)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final data = query.docs.first.data();
        final studentAttendance = data?['studentAttendance'];
        
        if (studentAttendance != null && studentAttendance is Map) {
          final Map<String, Map<String, bool>> result = {};
          
          studentAttendance.forEach((studentId, activities) {
            if (activities is Map) {
              final Map<String, bool> activityMap = {};
              activities.forEach((activity, attended) {
                if (attended is bool) {
                  activityMap[activity.toString()] = attended;
                } else if (attended is bool?) {
                  activityMap[activity.toString()] = attended ?? false;
                } else if (attended is String) {
                  activityMap[activity.toString()] = attended.toLowerCase() == 'true';
                } else if (attended is int) {
                  activityMap[activity.toString()] = attended == 1;
                } else {
                  activityMap[activity.toString()] = false;
                }
              });
              result[studentId.toString()] = activityMap;
            }
          });
          
          print('📊 Loaded group attendance with ${result.length} students');
          return result;
        }
      }
      print('📊 No existing group attendance found');
      return {};
    } catch (error) {
      print('❌ Error getting group attendance: $error');
      return {};
    }
  }

  List<Person> filterByClass(String classFilter) {
    if (classFilter.isEmpty) return _filteredPersons;
    
    if (classFilter.contains('|')) {
      return _filteredPersons.where((person) => person.classGrade.startsWith(classFilter)).toList();
    } else {
      return _filteredPersons.where((person) => person.classLevel == classFilter).toList();
    }
  }

  List<Person> getStudentsByGrade(String gradeFilter) {
    return filterByClass(gradeFilter);
  }

  // ================== UTILITY METHODS ==================
  
  List<Person> sortPersons({bool byName = true, bool ascending = true}) {
    final sorted = List<Person>.from(_filteredPersons);
    sorted.sort((a, b) {
      if (byName) {
        return ascending ? a.name.compareTo(b.name) : b.name.compareTo(a.name);
      } else {
        return ascending ? a.birthDate.compareTo(b.birthDate) : b.birthDate.compareTo(a.birthDate);
      }
    });
    return sorted;
  }
  
  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}