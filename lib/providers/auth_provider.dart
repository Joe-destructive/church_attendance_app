// auth_provider.dart - UPDATED with proper mapping
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthProvider with ChangeNotifier {
  static const String _authKey = 'user_auth';
  
  String? _currentService;
  bool _isLoggedIn = false;
  bool _isAdmin = false;
  String? _userId;
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Service constants
  static const List<String> _serviceNames = [
    'admin',
    'إبتدائي-أ',
    'إبتدائي-ب', 
    'إبتدائي-ج',
    'إعدادي',
    'ثانوي',
    'شباب'
  ];

  String? get currentService => _currentService;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _isAdmin;
  String? get currentUserId => _userId;

  AuthProvider() {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    final authData = prefs.getString(_authKey);
    
    if (authData != null) {
      try {
        final data = json.decode(authData) as Map<String, dynamic>;
        _currentService = data['service'];
        _userId = data['userId'] ?? 'unknown';
        _isAdmin = _currentService == 'admin';
        _isLoggedIn = true;
        
        print('✅ Loaded auth state: $_currentService');
        notifyListeners();
      } catch (e) {
        print('Error loading auth state: $e');
        await logout();
      }
    }
  }

  Future<void> login(String service) async {
    if (!_serviceNames.contains(service) && service != 'admin') {
      throw Exception('Invalid service name: $service');
    }
    
    final prefs = await SharedPreferences.getInstance();
    final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    
    final authData = json.encode({
      'service': service,
      'userId': userId,
      'login_time': DateTime.now().toIso8601String(),
    });
    
    await prefs.setString(_authKey, authData);
    
    _currentService = service;
    _userId = userId;
    _isAdmin = service == 'admin';
    _isLoggedIn = true;
    
    print('✅ Logged in as: $service (Admin: $_isAdmin)');
    
    // Initialize FCM
    _initializeFCM();
    
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authKey);
    
    _currentService = null;
    _userId = null;
    _isAdmin = false;
    _isLoggedIn = false;
    
    print('✅ Logged out');
    notifyListeners();
  }

  // CRITICAL FIX: Map service names to Firebase classGrade format
  String? get serviceClassGradeFilter {
    if (!_isLoggedIn || _currentService == null) return null;
    
    print('🔄 Mapping service "$_currentService" to Firebase format...');
    
    switch (_currentService) {
      case 'إعدادي':
        print('   → إعدادي');
        return 'إعدادي';
      case 'ثانوي':
        print('   → ثانوي');
        return 'ثانوي';
      case 'شباب':
        print('   → شباب');
        return 'شباب';
      case 'إبتدائي-أ':
        print('   → إبتدائي|مرحلة أ');
        return 'إبتدائي|مرحلة أ';
      case 'إبتدائي-ب':
        print('   → إبتدائي|مرحلة ب');
        return 'إبتدائي|مرحلة ب';
      case 'إبتدائي-ج':
        print('   → إبتدائي|مرحلة ج');
        return 'إبتدائي|مرحلة ج';
      default:
        print('   → null (admin or unknown)');
        return null;
    }
  }

  // NEW: Get the class level part only (for broader filtering)
  String? get serviceClassLevel {
    if (!_isLoggedIn || _currentService == null) return null;
    
    if (_currentService!.contains('إبتدائي')) {
      return 'إبتدائي';
    }
    return _currentService;
  }

  // Check if user can access a specific class grade
  bool canAccessClassGrade(String classGrade) {
    if (!_isLoggedIn) {
      print('❌ Not logged in');
      return false;
    }
    if (_isAdmin) {
      print('✅ Admin can access everything');
      return true;
    }
    
    print('🔍 Checking access for class grade: $classGrade');
    print('   Current service: $_currentService');
    print('   Service filter: $serviceClassGradeFilter');
    
    // Get the service filter
    final filter = serviceClassGradeFilter;
    if (filter == null) return false;
    
    // Parse the class grade
    final classLevel = _extractClassLevel(classGrade);
    final classStage = _extractClassStage(classGrade);
    
    print('   Class level: $classLevel, Class stage: $classStage');
    
    if (filter.contains('|')) {
      // Filter like "إبتدائي|مرحلة أ"
      final parts = filter.split('|');
      final filterLevel = parts[0];
      final filterStage = parts[1];
      
      final canAccess = classLevel == filterLevel && classGrade.contains(filterStage);
      print('   Can access (level + stage): $canAccess');
      return canAccess;
    } else {
      // Filter like "إعدادي", "ثانوي", "شباب"
      final canAccess = classLevel == filter;
      print('   Can access (level only): $canAccess');
      return canAccess;
    }
  }

  // Helper method to extract class level from classGrade
  String _extractClassLevel(String classGrade) {
    if (classGrade.startsWith('إبتدائي')) return 'إبتدائي';
    if (classGrade.startsWith('إعدادي')) return 'إعدادي';
    if (classGrade.startsWith('ثانوي')) return 'ثانوي';
    if (classGrade.startsWith('شباب')) return 'شباب';
    return classGrade;
  }

  // Helper method to extract class stage from classGrade
  String? _extractClassStage(String classGrade) {
    if (classGrade.contains('مرحلة أ')) return 'مرحلة أ';
    if (classGrade.contains('مرحلة ب')) return 'مرحلة ب';
    if (classGrade.contains('مرحلة ج')) return 'مرحلة ج';
    return null;
  }

  // Get allowed grades for current service
  List<String> getAllowedGrades() {
    if (!_isLoggedIn) return [];
    if (_isAdmin) {
      return [
        'إعدادي',
        'ثانوي',
        'شباب',
        'إبتدائي|مرحلة أ',
        'إبتدائي|مرحلة ب',
        'إبتدائي|مرحلة ج'
      ];
    }
    
    switch (_currentService) {
      case 'إعدادي':
        return ['إعدادي'];
      case 'ثانوي':
        return ['ثانوي'];
      case 'شباب':
        return ['شباب'];
      case 'إبتدائي-أ':
        return ['إبتدائي|مرحلة أ'];
      case 'إبتدائي-ب':
        return ['إبتدائي|مرحلة ب'];
      case 'إبتدائي-ج':
        return ['إبتدائي|مرحلة ج'];
      default:
        return [];
    }
  }

  // Deprecated - use canAccessClassGrade instead
  bool canAccessServiceData(String serviceData) {
    return canAccessClassGrade(serviceData);
  }

  // Rest of the file (FCM methods) remains the same...
  Future<void> _initializeFCM() async {
    try {
      final token = await _messaging.getToken();
      print('FCM Token: $token');
      
      if (_isAdmin && token != null && _userId != null) {
        await _saveFCMToken(token);
      }
      
      _setupMessageHandlers();
      
    } catch (e) {
      print('FCM initialization error: $e');
    }
  }

  Future<void> _saveFCMToken(String token) async {
    try {
      await _firestore
          .collection('user_devices')
          .doc(_userId)
          .set({
            'fcmToken': token,
            'isAdmin': true,
            'service': _currentService,
            'userId': _userId,
            'lastUpdated': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
      
      print('✅ Admin FCM token stored in Firestore');
    } catch (e) {
      print('❌ Error saving FCM token: $e');
    }
  }

  void _setupMessageHandlers() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📱 Message received: ${message.notification?.title}');
      _handleNotification(message);
    });
    
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        print('📱 App opened with notification: ${message.data}');
        _handleNotification(message);
      }
    });
    
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📱 App opened from background: ${message.data}');
      _handleNotification(message);
    });
  }

  void _handleNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification != null) {
      print('Notification Title: ${notification.title}');
      print('Notification Body: ${notification.body}');
    }
    
    final data = message.data;
    if (data.isNotEmpty) {
      print('Notification Data: $data');
    }
  }
}