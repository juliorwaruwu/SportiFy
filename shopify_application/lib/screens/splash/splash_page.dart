import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';

// import '../home/home_page.dart';
// import '../auth/login_page.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Timer untuk delay splash 2 detik lalu cek login
    Timer(const Duration(seconds: 2), _checkLogin);
  }

  void _checkLogin() {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // kalau belum login
      Navigator.pushReplacementNamed(context, "/login");
    } else {
      // kalau sudah login
      Navigator.pushReplacementNamed(context, "/home");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0C0C0C), Color(0xFF1E1E1E), Color(0xFF122118)],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/images/logo_1.png", height: 150),
            const SizedBox(height: 30),
            Column(
              children: [
                Text(
                  "Sportify",
                  style: GoogleFonts.bebasNeue(
                    textStyle: const TextStyle(
                      fontSize: 56,
                      color: Colors.white,
                      letterSpacing: 4,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Text(
                //   "Application",
                //   style: GoogleFonts.orbitron(
                //     textStyle: const TextStyle(
                //       fontSize: 28,
                //       color: Color.fromARGB(255, 238, 243, 240),
                //       letterSpacing: 3,
                //       fontWeight: FontWeight.w600,
                //     ),
                //   ),
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
