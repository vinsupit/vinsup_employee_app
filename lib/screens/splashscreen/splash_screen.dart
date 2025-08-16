import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 2), () {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // User is already logged in
        Get.offAllNamed('/dashboard');  // Go directly to dashboard
      } else {
        // Not logged in
        Get.offAllNamed('/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        backgroundColor: VinsupTheme.primaryColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                backgroundColor: Colors.white,
                radius: 100,
                child: Image.asset('assets/images/logo.png', height: 150),
              ),
              const SizedBox(height: 10),
              Text(
                'Vinsup Infotech Private Limited',
                style: VinsupTheme.headlineSmall(Colors.white, FontWeight.bold),
              ),
              Text(
                'Ayikudi',
                style: VinsupTheme.headlineSmall(Colors.white, FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
