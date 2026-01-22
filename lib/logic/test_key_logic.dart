import 'dart:async';
import 'package:flutter/material.dart';
import '../services/key_manager.dart';

class TestKeyLogic {
  bool isGenerating = false;
  String message = '';
  bool emailAppOpened = false;
  Map<String, String>? generatedKeys;
  String? adminKey;
  
  BuildContext? _context;
  
  void initialize(BuildContext context) {
    _context = context;
  }
  
  String get currentCopticYear => KeyManager.getCurrentCopticYear().toString();
  bool get is1ToutToday => KeyManager.is1ToutToday();
  
  Future<void> generateKeysNow() async {
    if (_context == null) return;
    
    setState(() {
      isGenerating = true;
      message = 'جاري توليد المفاتيح...';
      generatedKeys = null;
      adminKey = null;
    });
    
    try {
      final result = await KeyManager.generateKeysNow();
      
      final keys = result['keys'] as Map<String, String>;
      final emailStatus = result['emailStatus'] as Map<String, dynamic>;
      final adminKeyResult = result['adminKey'] as String;
      
      final emailSuccess = emailStatus['success'] as bool;
      final emailMessage = emailStatus['message'] as String;
      
      setState(() {
        generatedKeys = keys;
        adminKey = adminKeyResult;
        emailAppOpened = emailSuccess;
        message = '✅ تم توليد المفاتيح وحفظها محلياً\n'
                 '📧 حالة البريد: ${emailSuccess ? "تم فتح تطبيق البريد" : "لم يفتح تطبيق البريد"}\n'
                 '🔑 مفتاح المسؤول جاهز للاستخدام';
      });
    } catch (e) {
      setState(() {
        message = '❌ خطأ في توليد المفاتيح: $e';
        emailAppOpened = false;
      });
    } finally {
      setState(() => isGenerating = false);
    }
  }
  
  void showKeysDialog() {
    notifyShowKeys?.call();
  }
  
  void showAllKeysDialog() {
    notifyShowAllKeys?.call();
  }
  
  // Callbacks
  Function()? onStateChanged;
  Function()? notifyShowKeys;
  Function()? notifyShowAllKeys;
  
  void setState(void Function() callback) {
    callback();
    notifyStateChanged();
  }
  
  void notifyStateChanged() {
    onStateChanged?.call();
  }
}