import 'package:flutter/material.dart';
 import 'screens/splash_screen.dart';

void main() {
  runApp(const TruthLensAI());
}

class TruthLensAI extends StatelessWidget {
  const TruthLensAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "TruthLens AI",
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
        scaffoldBackgroundColor: const Color(0xff0B1020),
        useMaterial3: true,
      ),
    
     home: const SplashScreen(),
    );
  }
}