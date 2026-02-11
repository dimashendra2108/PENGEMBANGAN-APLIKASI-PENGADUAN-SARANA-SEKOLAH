import 'package:animate_do/animate_do.dart';
import 'package:aplikasipengaduan/admin_home.dart';
import 'package:aplikasipengaduan/daftar_admin.dart';
import 'package:aplikasipengaduan/firebase_options.dart';
import 'package:aplikasipengaduan/login_admin.dart';
import 'package:aplikasipengaduan/login_page.dart'; 
import 'package:aplikasipengaduan/student_home.dart';
import 'package:aplikasipengaduan/widgets/animated_loading.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import 'complaint/complaint_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (!kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ComplaintProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SARPRAS Go',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade900),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/landing': (context) => const LoginPage(), 
          '/login_admin': (context) => const AdminLoginPage(),
          '/admin_home': (context) => const AdminHomePage(),
          '/daftar_admin': (context) => const AdminDaftarPage(),
          '/student_home': (context) => const StudentHomePage(),
        },
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkSession();
  }

  void checkSession() async {
    // Loading sebentar 3 detik
    await Future.delayed(const Duration(seconds: 3));
    
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    String? role = prefs.getString('role');

    if (!mounted) return;

    if (isLoggedIn && role != null) {
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin_home');
      } else if (role == 'siswa') {
        Navigator.pushReplacementNamed(context, '/student_home');
      } else {
        Navigator.pushReplacementNamed(context, '/landing');
      }
    } else {
      Navigator.pushReplacementNamed(context, '/landing');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade900, Colors.blue.shade600, Colors.red.shade900],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElasticIn(
              duration: const Duration(milliseconds: 2000),
              child: Image.asset('lib/widgets/Logo2.png', width: 280),
            ),
            const SizedBox(height: 20),
            const AnimatedColorLoadingIndicator(size: 40, strokeWidth: 4),
          ],
        ),
      ),
    );
  }
}

//tezs