import 'package:flutter/material.dart';
import '../ui/login_ui.dart';
import '../logic/login_logic.dart';
import 'home_screen.dart';
import 'test_key_screen.dart'; // For emergency mode

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late LoginLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = LoginLogic();
    _logic.onStateChanged = _refreshUI;
    _logic.notifyEmergencyMode = _handleEmergencyMode;
    _logic.notifyLoginSuccess = _handleLoginSuccess;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _logic.initialize(context);
  }

  void _refreshUI() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleEmergencyMode() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TestKeyScreen()),
    );
  }

  void _handleLoginSuccess() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoginUI(
      currentCopticYear: _logic.currentCopticYear,
      is1ToutToday: _logic.is1ToutToday,
      emergencyMode: _logic.emergencyMode,
      selectedService: _logic.selectedService,
      keyInput: _logic.keyInput,
      isLoading: _logic.isLoading,
      showPassword: _logic.showPassword,
      errorMessage: _logic.errorMessage,
      services: _logic.services,
      onIconTap: _logic.onIconTap,
      onServiceChanged: _logic.setService,
      onKeyChanged: _logic.setKey,
      onTogglePassword: _logic.togglePassword,
      onLogin: _logic.login,
    );
  }
}