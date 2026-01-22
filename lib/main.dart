import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'providers/attendance_provider.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('❌ Firebase initialization failed: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
      ],
      child: MaterialApp(
        title: 'Church Attendance',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          textTheme: GoogleFonts.tajawalTextTheme(),
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initializeProviders();
  }

  void _initializeProviders() {
    // Wait for next frame to ensure providers are available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
        
        print('🔄 Initializing providers...');
        print('   Auth service: ${authProvider.currentService}');
        print('   Is admin: ${authProvider.isAdmin}');
        
        // Connect providers
        attendanceProvider.setAuthProvider(authProvider);
        
        // Initialize attendance data
        if (authProvider.isLoggedIn) {
          print('👤 User is logged in, initializing attendance data...');
          attendanceProvider.initializeWithService();
        } else {
          print('👤 User not logged in yet');
        }
        
        setState(() {
          _initialized = true;
        });
      } catch (e) {
        print('❌ Error initializing providers: $e');
        // Retry after delay
        Future.delayed(const Duration(milliseconds: 500), () {
          _initializeProviders();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    if (!_initialized) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('جاري التهيئة...'),
            ],
          ),
        ),
      );
    }
    
    if (!authProvider.isLoggedIn) {
      return const LoginScreen();
    }
    
    return const HomeScreen();
  }
}