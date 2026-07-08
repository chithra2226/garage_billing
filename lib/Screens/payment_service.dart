import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class PaymentQRScreen extends StatelessWidget {
  final double amount;
  final String upiId;

  const PaymentQRScreen({
    super.key,
    required this.amount,
    required this.upiId,
  });

  @override
  Widget build(BuildContext context) {
    // This encodes your ID and the specific bill amount into the QR
    final String upiUrl = "upi://pay?pa=$upiId&pn=GarageName&am=${amount.toStringAsFixed(2)}&cu=INR&tn=GaragePayment";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan to Pay"),
        backgroundColor: Colors.red[800],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Scan with any UPI App",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "Amount to pay: ₹${amount.toStringAsFixed(2)}",
                style: const TextStyle(fontSize: 24, color: Colors.red, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              // The Dynamic QR Generator
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 10)],
                ),
                child: QrImageView(
                  data: upiUrl,
                  version: QrVersions.auto,
                  size: 280.0,
                  errorStateBuilder: (cxt, err) => const Text("Error generating QR"),
                ),
              ),

              const SizedBox(height: 30),
              const Text(
                "The amount is locked for your security.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}