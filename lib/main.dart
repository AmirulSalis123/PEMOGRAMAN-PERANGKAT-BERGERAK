import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'splash_screen.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'admin_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warung Ajib',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isLoggedIn = false;
  bool _isAdmin = false;
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    // Tambahkan delay untuk splash screen
    await Future.delayed(const Duration(seconds: 2));

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    
    setState(() {
      _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      _isAdmin = prefs.getBool('isAdminLoggedIn') ?? false;
      _userEmail = prefs.getString('email');
      _isLoading = false;
    });
    
    // Debug logging
    print('Login Status Check:');
    print('- isLoggedIn: $_isLoggedIn');
    print('- isAdmin: $_isAdmin');
    print('- email: $_userEmail');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return SplashScreen(); // HAPUS 'const' dari sini
    }

    // Debug routing decision
    print('Routing Decision:');
    print('-> isLoggedIn: $_isLoggedIn');
    print('-> isAdmin: $_isAdmin');
    print('-> Routing to: ${_isLoggedIn ? (_isAdmin ? 'AdminDashboard' : 'UserDashboard') : 'LoginScreen'}');

    if (_isLoggedIn) {
      if (_isAdmin) {
        return const AdminDashboardScreen();
      } else {
        return const DashboardScreen();
      }
    } else {
      return const LoginScreen();
    }
  }
}