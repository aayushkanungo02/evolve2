import 'package:evolve4/Pages/home_screen.dart';
import 'package:evolve4/firebase_options.dart';
import 'package:evolve4/splashscreen/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'Pages/home.dart';
import 'menu/notification.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Evolve',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SplashScreen(),
      navigatorKey: navigatorKey,
      routes: {
        '/notification_screen': (context) => NotificationScreen(),
        '/home': (context) => HomePage(),
        '/login': (context) => HomeScreen(),
      },
    );
  }
}
