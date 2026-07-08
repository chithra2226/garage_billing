import 'package:flutter/foundation.dart'; // Use foundation for debugPrint
import 'package:url_launcher/url_launcher.dart';

class PaymentService {
  static Future<void> initiateUpiPayment({
    required double amount,
    required String upiId,
    required String payeeName,
  }) async {
    final Uri upiUri = Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: {
        'pa': upiId, // Payee Address
        'pn': payeeName, // Payee Name
        'am': amount.toStringAsFixed(2), // Amount
        'cu': 'INR', // Currency
        'tn': 'Garage Payment', // Transaction Note
      },
    );

    // Check if the device can handle the UPI intent
    if (await canLaunchUrl(upiUri)) {
      await launchUrl(upiUri, mode: LaunchMode.externalApplication);
    } else {
      // This will trigger if no UPI app is installed OR
      // if AndroidManifest.xml wasn't configured correctly.
      debugPrint("Could not launch UPI app. Check Manifest <queries> configuration.");
    }
  }
}