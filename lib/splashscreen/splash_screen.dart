import 'dart:async';

import 'package:flutter/material.dart';

import '../Pages/home_screen.dart';

class SplashScreen extends StatefulWidget {
  // ✅ Change StatelessWidget to StatefulWidget
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(),
        ), // Ensure HomeScreen exists
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: Image.asset('assets/images/evolve.jpg', fit: BoxFit.cover),
      ),
    );
  }
}
