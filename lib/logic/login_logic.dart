import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/key_manager.dart';
import '../providers/auth_provider.dart';

class LoginLogic {
  String selectedService = '';
  String keyInput = '';
  bool isLoading = false;
  bool showPassword = false;
  String errorMessage = '';
  
  // Emergency mode
  int tapCount = 0;
  DateTime? lastTap;
  bool emergencyMode = false;
  
  BuildContext? _context;
  
  List<String> get services => KeyManager.services;
  
  void initialize(BuildContext context) {
    _context = context;
    _initializeKeyManager();
  }
  
  Future<void> _initializeKeyManager() async {
    await KeyManager.initialize();
    notifyStateChanged();
  }
  
  String get currentCopticYear => KeyManager.getCurrentCopticYear().toString();
  bool get is1ToutToday => KeyManager.is1ToutToday();
  
  void onIconTap() {
    final now = DateTime.now();
    if (lastTap != null && now.difference(lastTap!) < const Duration(seconds: 2)) {
      tapCount++;
      if (tapCount >= 3) {
        tapCount = 0;
        notifyEmergencyMode?.call();
      }
    } else {
      tapCount = 1;
    }
    lastTap = now;
  }
  
  void setService(String service) {
    selectedService = service;
    errorMessage = '';
    notifyStateChanged();
  }
  
  void setKey(String key) {
    keyInput = key;
    errorMessage = '';
    notifyStateChanged();
  }
  
  void togglePassword() {
    showPassword = !showPassword;
    notifyStateChanged();
  }
  
  Future<void> login() async {
    if (_context == null) return;
    
    if (selectedService.isEmpty) {
      errorMessage = 'الرجاء اختيار الخدمة';
      notifyStateChanged();
      return;
    }
    
    if (keyInput.isEmpty) {
      errorMessage = 'الرجاء إدخال المفتاح';
      notifyStateChanged();
      return;
    }
    
    isLoading = true;
    errorMessage = '';
    notifyStateChanged();
    
    try {
      final isValid = await KeyManager.validateKey(
        keyInput.trim(),
        selectedService,
      );
      
      if (isValid) {
        final authProvider = Provider.of<AuthProvider>(_context!, listen: false);
        await authProvider.login(selectedService);
        notifyLoginSuccess?.call();
      } else {
        errorMessage = 'مفتاح غير صالح لهذه الخدمة';
      }
    } catch (e) {
      errorMessage = 'خطأ في التحقق: $e';
    } finally {
      isLoading = false;
      notifyStateChanged();
    }
  }
  
  // Callbacks
  Function()? onStateChanged;
  Function()? notifyEmergencyMode;
  Function()? notifyLoginSuccess;
  
  void notifyStateChanged() {
    onStateChanged?.call();
  }
}