import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:garage_billing/Models/garage_profile.dart';
import 'package:garage_billing/Screens/dashboard_screen.dart';
import 'package:garage_billing/screens/setup_screen.dart';
import 'package:garage_billing/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  final bool isFirstTime = prefs.getBool('is_first_time') ?? true;

  if (isFirstTime) {
    await StorageService.saveProfile(
      GarageProfile(
        ownerName: "Annamalai",
        garageName: "AP MOTORS",
        phone: "9384908419",
        altPhone: "6382409027",
        email: "sakthicva7210@gmail.com",
        address:
            "SRK Complex, Opposite Maruti Suzuki Arena, Velayuthapuram, Kovilpatti",
        welcomeQuote:
            "Your vehicle, our responsibility, accurate billing, trusted service",
        logoPath: "assets/logo.png",
      ),
    );

    await prefs.setBool('is_first_time', false);
  }

  runApp(const MyApp(isSetupDone: true));
}

class MyApp extends StatelessWidget {
  final bool isSetupDone;

  const MyApp({super.key, required this.isSetupDone});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'AP MOTORS - Garage Billing',

      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF512DA8),
          brightness: Brightness.light,
        ),

        scaffoldBackgroundColor: const Color(0xFFF7F8FC),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF512DA8),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),

        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),

        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),

      // Smooth scrolling and desktop scrollbar support.
      builder: (context, child) {
        return ScrollConfiguration(
          behavior: const MaterialScrollBehavior().copyWith(
            scrollbars: true,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },

      home: isSetupDone ? const DashboardScreen() : const SetupScreen(),
    );
  }
}
