import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class PaymentQRScreen extends StatelessWidget {
  final double amount;
  final String upiId;

  const PaymentQRScreen({super.key, required this.amount, required this.upiId});

  @override
  Widget build(BuildContext context) {
    final String payeeVpa = "sakthicva7210@oksbi";

    final String amountString = amount.toStringAsFixed(2);
    final String note = "GaragePayment";

    final Uri upiUri = Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: {
        'pa': payeeVpa,

        'am': amountString,
        'cu': 'INR',
        'tn': note,
      },
    );
    final String upiUrl = upiUri.toString();

    // This is the "Magic String" that locks the amount
// Use this exact structure
    return Scaffold(
      appBar: AppBar(title: const Text("Scan to Pay")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Pay ₹${amount.toStringAsFixed(2)}",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // This generates the QR code on the fly
            QrImageView(
              data: upiUrl,
              version: QrVersions.auto,
              size: 280.0,
            ),
          ],
        ),
      ),
    );
  }
}