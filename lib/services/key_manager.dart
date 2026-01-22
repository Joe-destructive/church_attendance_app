import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'coptic_calendar_service.dart';

class KeyManager {
  static const String _keysKey = 'service_keys';
  static const String _lastSyncTimeKey = 'last_sync_time';
  static const String _lastGeneratedYearKey = 'last_generated_coptic_year';
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Collection path for keys in Firestore - FIXED PATH
  static const String _firestoreKeysDoc = 'system_keys/current'; // Document path
  // OR if you want in system collection:
  // static const String _firestoreKeysDoc = 'system/current_keys';
  
  // List of خدمات
  static final List<String> services = [
    'إبتدائي-أ',
    'إبتدائي-ب',
    'إبتدائي-ج',
    'إعدادي',
    'ثانوي',
    'شباب',
    'admin',
  ];

  static const String _chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  // Initialize
  static Future<void> initialize() async {
    await _checkAndGenerateYearlyKeys();
    await _syncKeysFromFirestore(); // Initial sync on app start
  }

  // Check if new Coptic year and generate keys
  static Future<void> _checkAndGenerateYearlyKeys() async {
    final prefs = await SharedPreferences.getInstance();
    final currentCopticYear = getCurrentCopticYear();
    final lastGeneratedYear = prefs.getInt(_lastGeneratedYearKey) ?? 0;

    if (currentCopticYear != lastGeneratedYear) {
      print('🔄 السنة القبطية الجديدة $currentCopticYear - توليد مفاتيح جديدة');
      
      final newKeys = _generateKeysForYear(currentCopticYear);
      await _saveKeysLocally(newKeys, currentCopticYear);
      await uploadKeysToFirestore(newKeys, currentCopticYear); // Sync immediately
      await sendNewKeysNotification(newKeys, currentCopticYear);
      await prefs.setInt(_lastGeneratedYearKey, currentCopticYear);
    }
  }

  // Sync keys from Firestore - Checks if remote is newer
  static Future<void> _syncKeysFromFirestore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSyncTime = prefs.getString(_lastSyncTimeKey);
      
      final doc = await _firestore.doc(_firestoreKeysDoc).get(); // FIXED: using doc()
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final year = data['year'] as int;
        final keys = Map<String, String>.from(data['keys'] as Map);
        final generatedDate = data['generated_date'] as String;
        final firestoreTimestamp = data['last_updated'] ?? generatedDate;
        
        // Check if remote is newer than local
        final localKeysJson = prefs.getString(_keysKey);
        bool shouldUpdate = true;
        
        if (localKeysJson != null && lastSyncTime != null) {
          try {
            final localData = json.decode(localKeysJson) as Map<String, dynamic>;
            final localYear = localData['year'] as int;
            final localTimestamp = localData['last_updated'] ?? localData['generated_date'];
            
            // Don't update if local is same year and newer/equal timestamp
            if (localYear == year && localTimestamp == firestoreTimestamp) {
              shouldUpdate = false;
            }
          } catch (e) {
            print('⚠️ Error comparing timestamps: $e');
          }
        }
        
        if (shouldUpdate) {
          final keysJson = json.encode({
            'year': year,
            'keys': keys,
            'generated_date': generatedDate,
            'last_updated': firestoreTimestamp,
            'synced_from_firestore': true,
            'synced_at': DateTime.now().toIso8601String(),
          });
          
          await prefs.setString(_keysKey, keysJson);
          await prefs.setInt(_lastGeneratedYearKey, year);
          await prefs.setString(_lastSyncTimeKey, DateTime.now().toIso8601String());
          
          print('✅ تم مزامنة المفاتيح من Firestore للسنة $year');
        } else {
          print('📱 المفاتيح المحلية حديثة - لا حاجة للمزامنة');
        }
      } else {
        print('📭 لا توجد مفاتيح في Firestore بعد');
      }
    } catch (e) {
      print('⚠️ تعذر مزامنة المفاتيح من Firestore: $e');
    }
  }

  // PUBLIC: Upload keys to Firestore with timestamp
  static Future<void> uploadKeysToFirestore(Map<String, String> keys, int year) async {
    try {
      final now = DateTime.now().toIso8601String();
      await _firestore.doc(_firestoreKeysDoc).set({ // FIXED: using doc()
        'year': year,
        'keys': keys,
        'generated_date': now,
        'last_updated': now,
        'generated_by': 'system_auto',
      }, SetOptions(merge: true));
      
      // Update local sync time
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastSyncTimeKey, now);
      
      print('✅ تم رفع المفاتيح إلى Firestore وتحديث الطابع الزمني');
    } catch (e) {
      print('❌ خطأ في رفع المفاتيح إلى Firestore: $e');
      throw Exception('تعذر حفظ المفاتيح في السحابة');
    }
  }

  // Force sync from Firestore (for manual refresh)
  static Future<void> forceSyncFromFirestore() async {
    print('🔄 إجبار مزامنة المفاتيح من Firestore');
    await _syncKeysFromFirestore();
  }

  // PUBLIC: Send push notification (now just saves to Firestore)
  static Future<void> sendNewKeysNotification(Map<String, String> keys, int year) async {
    try {
      final adminKey = keys['admin'] ?? '';
      
      await _firestore.collection('admin_notifications').add({
        'type': 'new_coptic_year_keys',
        'year': year,
        'admin_key': adminKey,
        'timestamp': DateTime.now().toIso8601String(),
        'message': 'تم توليد مفاتيح جديدة للسنة القبطية $year. افتح التطبيق لعرضها.',
        'read': false,
      });
      
      print('📱 تم إعداد إشعار للمسؤولين بالمفاتيح الجديدة');
    } catch (e) {
      print('⚠️ تعذر إعداد الإشعار: $e');
    }
  }

  // Generate keys
  static Map<String, String> _generateKeysForYear(int copticYear) {
    final random = Random();
    final keys = <String, String>{};
    
    for (final service in services) {
      final randomPart = List.generate(6, (_) => 
        _chars[random.nextInt(_chars.length)]
      ).join();
      keys[service] = '$service-$copticYear-$randomPart';
    }
    
    return keys;
  }

  // Save keys locally with timestamp
  static Future<void> _saveKeysLocally(Map<String, String> keys, int year) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toIso8601String();
    final keysJson = json.encode({
      'year': year,
      'keys': keys,
      'generated_date': now,
      'last_updated': now,
      'source': 'local_generation',
    });
    await prefs.setString(_keysKey, keysJson);
    await prefs.setString(_lastSyncTimeKey, now);
  }

  // Validate a key with sync check
  static Future<bool> validateKey(String enteredKey, String selectedService) async {
    // First check local
    final prefs = await SharedPreferences.getInstance();
    final keysJson = prefs.getString(_keysKey);
    
    if (keysJson == null) {
      // No local keys, sync from Firestore
      await _syncKeysFromFirestore();
      return await validateKey(enteredKey, selectedService);
    }
    
    try {
      final data = json.decode(keysJson) as Map<String, dynamic>;
      final currentYear = getCurrentCopticYear();
      final storedYear = data['year'] as int;
      
      if (storedYear != currentYear) {
        // Different year, sync to get current keys
        await _syncKeysFromFirestore();
        return await validateKey(enteredKey, selectedService);
      }
      
      final keys = Map<String, String>.from(data['keys'] as Map);
      final expectedKey = keys[selectedService];
      
      return enteredKey == expectedKey;
    } catch (e) {
      // If local validation fails, try syncing once
      await _syncKeysFromFirestore();
      return await validateKey(enteredKey, selectedService);
    }
  }

  // Get key for a service with sync
  static Future<String?> getKeyForService(String service) async {
    final prefs = await SharedPreferences.getInstance();
    final keysJson = prefs.getString(_keysKey);
    
    if (keysJson == null) {
      await _syncKeysFromFirestore();
      return await getKeyForService(service);
    }
    
    try {
      final data = json.decode(keysJson) as Map<String, dynamic>;
      final currentYear = getCurrentCopticYear();
      final storedYear = data['year'] as int;
      
      // Sync if years don't match
      if (storedYear != currentYear) {
        await _syncKeysFromFirestore();
        return await getKeyForService(service);
      }
      
      final keys = Map<String, String>.from(data['keys'] as Map);
      return keys[service];
    } catch (e) {
      await _syncKeysFromFirestore();
      return await getKeyForService(service);
    }
  }

  // Force key generation with immediate sync
  static Future<Map<String, dynamic>> generateKeysNow() async {
    print('🔄 إجبار توليد المفاتيح الآن');
    
    final prefs = await SharedPreferences.getInstance();
    final currentCopticYear = getCurrentCopticYear();
    
    final newKeys = _generateKeysForYear(currentCopticYear);
    await _saveKeysLocally(newKeys, currentCopticYear);
    await uploadKeysToFirestore(newKeys, currentCopticYear); // Immediate sync
    await prefs.setInt(_lastGeneratedYearKey, currentCopticYear);
    await sendNewKeysNotification(newKeys, currentCopticYear);
    
    print('✅ تم توليد ومزامنة المفاتيح الجديدة');
    
    return {
      'keys': newKeys,
      'year': currentCopticYear,
      'adminKey': newKeys['admin'],
      'message': 'تم توليد ومزامنة المفاتيح عبر جميع الأجهزة',
      'synced': true,
    };
  }

  // Get all keys with sync check
  static Future<Map<String, String>?> getAllKeys() async {
    final prefs = await SharedPreferences.getInstance();
    final keysJson = prefs.getString(_keysKey);
    
    if (keysJson == null) {
      await _syncKeysFromFirestore();
      return await getAllKeys();
    }
    
    try {
      final data = json.decode(keysJson) as Map<String, dynamic>;
      final currentYear = getCurrentCopticYear();
      final storedYear = data['year'] as int;
      
      // Auto-sync if year mismatch
      if (storedYear != currentYear) {
        await _syncKeysFromFirestore();
        return await getAllKeys();
      }
      
      return Map<String, String>.from(data['keys'] as Map);
    } catch (e) {
      await _syncKeysFromFirestore();
      return await getAllKeys();
    }
  }

  // Get current Coptic year
  static int getCurrentCopticYear() {
    return CopticCalendarService.getCurrentCopticYear();
  }

  // Check if today is 1 Tout
  static bool is1ToutToday() {
    return CopticCalendarService.is1Tout();
  }

  // Check if keys exist
  static Future<bool> keysExist() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keysKey);
  }

  // Clear all keys
  static Future<void> clearKeys() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keysKey);
    await prefs.remove(_lastGeneratedYearKey);
    await prefs.remove(_lastSyncTimeKey);
    print('🗑️ تم مسح جميع المفاتيح المحلية');
  }

  // Check last sync time
  static Future<DateTime?> getLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    final syncTime = prefs.getString(_lastSyncTimeKey);
    if (syncTime != null) {
      return DateTime.parse(syncTime);
    }
    return null;
  }

  // Check for admin notifications
  static Future<List<Map<String, dynamic>>> getAdminNotifications() async {
    try {
      final snapshot = await _firestore
          .collection('admin_notifications')
          .where('read', isEqualTo: false)
          .orderBy('timestamp', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('⚠️ تعذر جلب الإشعارات: $e');
      return [];
    }
  }

  // Mark notification as read
  static Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('admin_notifications')
          .doc(notificationId)
          .update({'read': true});
    } catch (e) {
      print('⚠️ تعذر تحديث حالة الإشعار: $e');
    }
  }
}