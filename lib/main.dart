import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set the system navigation bar and status bar properties for premium blending
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF070D1F),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const SahulatIdApp());
}

class SahulatIdApp extends StatelessWidget {
  const SahulatIdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sahulat ID',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF070D1F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFB2C5FF),
          secondary: Color(0xFFE6C364),
          surface: Color(0xFF191F32),
          error: Color(0xFFFFB4AB),
        ),
        textTheme: ThemeData.dark().textTheme.apply(
              fontFamily: 'DM Sans',
            ),
      ),
      home: const SplashScreen(),
    );
  }
}
