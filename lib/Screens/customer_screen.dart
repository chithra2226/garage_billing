import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'spare_parts_screen.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final modelController = TextEditingController();
  final complaintController = TextEditingController();

  void next() {
    // Validation
    if (nameController.text.trim().isEmpty) {
      _showError("Please enter customer name");
      return;
    }
    if (phoneController.text.length != 10) {
      _showError("Phone number must be exactly 10 digits");
      return;
    }

    // Navigate to SparePartsScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SparePartsScreen(
          customerName: nameController.text.trim(),
          customerPhone: phoneController.text.trim(),
          vehicleModel: modelController.text.trim(),
          complaint: complaintController.text.trim(),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey.shade50,
      appBar: AppBar(
        title: const Text("Customer Details"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTextField(nameController, "Customer Name", Icons.person),
            _buildTextField(phoneController, "Phone Number", Icons.phone, isNumber: true),
            _buildTextField(modelController, "Vehicle Model", Icons.directions_car),
            _buildTextField(complaintController, "Complaint", Icons.report),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: next,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 4,
              ),
              child: const Text(
                "NEXT →",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController c, String label, IconData icon, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: c,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLength: isNumber ? 10 : null,
        inputFormatters: isNumber ? [FilteringTextInputFormatter.digitsOnly] : [],
        decoration: InputDecoration(
          counterText: isNumber ? "" : null,
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.indigo),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.indigo.withOpacity(0.1)),
          ),
        ),
      ),
    );
  }
}
