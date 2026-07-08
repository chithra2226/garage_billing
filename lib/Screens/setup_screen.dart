import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:garage_billing/Models/garage_profile.dart';
import '../services/storage_service.dart';
import '../Screens/dashboard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final ownerController = TextEditingController();
  final garageController = TextEditingController();
  final phoneController = TextEditingController();
  final altPhoneController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final quoteController = TextEditingController();

  File? logoFile;

  Future<void> pickLogo() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        logoFile = File(picked.path);
      });
    }
  }

  Future<void> saveData() async {
    // --- PASTE VALIDATION HERE ---
    if (garageController.text.isEmpty || ownerController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in the Owner and Garage names")),
      );
      return;
    }
    // -----------------------------

    // Save the profile data
    final profile = GarageProfile(
      ownerName: ownerController.text,
      garageName: garageController.text,
      phone: phoneController.text,
      altPhone: altPhoneController.text,
      email: emailController.text,
      address: addressController.text,
      welcomeQuote: quoteController.text,
      logoPath: logoFile?.path ?? "",
    );

    await StorageService.saveProfile(profile);

    // Mark setup as done!
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('setup_done', true);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Setup Saved Successfully")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const DashboardScreen(),
      ),
    );
  }

  Widget input(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Garage Setup"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickLogo,
              child: CircleAvatar(
                radius: 50,
                backgroundImage:
                logoFile != null ? FileImage(logoFile!) : null,
                child: logoFile == null
                    ? const Icon(Icons.add_a_photo, size: 40)
                    : null,
              ),
            ),

            const SizedBox(height: 20),

            input(ownerController, "Owner Name"),
            input(garageController, "Garage Name"),
            input(phoneController, "Phone Number"),
            input(altPhoneController, "Alternate Phone"),
            input(emailController, "Email"),
            input(addressController, "Address"),
            input(quoteController, "Welcome Quote"),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveData,
                child: const Text("Save & Continue"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}