import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garage_billing/Models/garage_profile.dart';
import 'screens/setup_screen.dart';
import 'Screens/dashboard_screen.dart';
import 'services/storage_service.dart';

void main() async {
  // 1. Ensure Flutter is ready to talk to native plugins
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Check if we need to seed the data (only once)
  final prefs = await SharedPreferences.getInstance();
  bool isFirstTime = prefs.getBool('is_first_time') ?? true;

  if (isFirstTime) {
    // 3. Pre-save some dummy data so the Dashboard doesn't crash
    await StorageService.saveProfile(GarageProfile(
      ownerName: "Annamalai",
      garageName: "AP MOTORS",
      phone: "9384908419",
      altPhone: "6382409027",
      email: "sakthicva7210@gmail.com",
      address: "SRK Complex,Opposite Maruti Suzuki Arena,Velayuthapuram,Kovilpatti",
      welcomeQuote: "Your vehicle,our responsibility,accurate billing,trusted service",
      logoPath: "assets/logo.png",
    ));
    await prefs.setBool('is_first_time', false);
  }

  // 4. Force the app to launch into the Dashboard
  runApp(const MyApp(isSetupDone: true));
}

class MyApp extends StatelessWidget {
  final bool isSetupDone;

  const MyApp({super.key, required this.isSetupDone});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Garage Billing App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // This logic is perfect - it uses the variable you passed in
      home: isSetupDone ? const DashboardScreen() : const SetupScreen(),
    );
  }
}