import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garage_billing/Models/garage_profile.dart';
class StorageService {

  // --- Profile Methods ---
  static Future<void> saveProfile(GarageProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('garage_profile', json.encode(profile.toMap()));
    await prefs.setBool('setup_done', true);
  }

  // ADD 'static' HERE:
  static Future<GarageProfile?> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('garage_profile');
    if (data == null) return null;
    return GarageProfile.fromMap(json.decode(data));
  }

  // --- Setup Method ---
  static Future<bool> isSetupDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('setup_done') ?? false;
  }

  // --- Bill & Stats Methods (The Single Source of Truth) ---

  // Use this for saving new bills
  static Future<void> saveBill(Map<String, dynamic> billData) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Save to history
    List<String> history = prefs.getStringList('bill_history') ?? [];
    history.add(json.encode(billData));
    await prefs.setStringList('bill_history', history);

    // 2. AUTO-COLLECT CUSTOMER
    // This logic checks if the customer exists; if not, it saves them automatically.
    List<String> customers = prefs.getStringList('customers_list') ?? [];

    bool exists = customers.any((c) {
      Map<String, dynamic> map = json.decode(c);
      return map['name'] == billData['customerName'];
    });

    if (!exists) {
      Map<String, dynamic> newCustomer = {
        'name': billData['customerName'],
        'phone': billData['customerPhone'],
      };
      customers.add(json.encode(newCustomer));
      await prefs.setStringList('customers_list', customers);
    }

    // 3. Update Stats (Income & Count)
    int count = prefs.getInt('bill_count') ?? 0;
    double income = prefs.getDouble('total_income') ?? 0.0;

    await prefs.setInt('bill_count', count + 1);
    await prefs.setDouble(
        'total_income', income + (billData['grandTotal'] as num).toDouble());
  }
  // Use this for deleting bills
  // Paste this to replace your current deleteBill method
  static Future<void> deleteBill(Map<String, dynamic> billToDelete) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Get current list
    List<String> historyStrings = prefs.getStringList('bill_history') ?? [];

    // 2. Remove the specific bill
    historyStrings.removeWhere((item) {
      Map<String, dynamic> b = json.decode(item);
      return b['invoiceNumber'] == billToDelete['invoiceNumber'];
    });

    // 3. Save the updated list back to storage
    await prefs.setStringList('bill_history', historyStrings);

    // 4. RECALCULATE STATS FROM SCRATCH
    // We don't use subtraction anymore. We sum everything in the list.
    double newTotalIncome = 0.0;
    for (String item in historyStrings) {
      Map<String, dynamic> b = json.decode(item);
      newTotalIncome += (b['grandTotal'] as num).toDouble();
    }

    // 5. Update stats with the actual, verified truth
    await prefs.setInt('bill_count', historyStrings.length);
    await prefs.setDouble('total_income', newTotalIncome);

    debugPrint("Stats synchronized. Count: ${historyStrings.length}, Income: $newTotalIncome");
  }

  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('bill_history') ?? [];
    return history
        .map((e) => Map<String, dynamic>.from(json.decode(e)))
        .toList();
  }
  // Use this for saving new customers
  static Future<void> saveCustomer(Map<String, dynamic> customerData) async {
  final prefs = await SharedPreferences.getInstance();
  List<String> customers = prefs.getStringList('customers_list') ?? [];
  customers.add(json.encode(customerData));
  await prefs.setStringList('customers_list', customers);
  }

// Fetching customers
  static Future<List<Map<String, dynamic>>> getCustomers() async {
  final prefs = await SharedPreferences.getInstance();
  List<String>? history = prefs.getStringList('customers_list');
  if (history == null) return [];

  return history
      .map((e) => Map<String, dynamic>.from(json.decode(e)))
      .toList();
  }

// Deleting customers
  static Future<void> deleteCustomer(int index) async {
  final prefs = await SharedPreferences.getInstance();
  List<String> customers = prefs.getStringList('customers_list') ?? [];

  if (index >= 0 && index < customers.length) {
  customers.removeAt(index);
  await prefs.setStringList('customers_list', customers);
  }
  }
  // Add this method to StorageService.dart

  // --- Add this method inside your StorageService class ---
  static Future<double> getTotalServiceIncome() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> historyStrings = prefs.getStringList('bill_history') ?? [];

    double totalServiceIncome = 0.0;
    for (String item in historyStrings) {
      Map<String, dynamic> b = json.decode(item);
      // This looks for the 'serviceCost' key we saved in your bill
      totalServiceIncome += (b['serviceCost'] as num?)?.toDouble() ?? 0.0;
    }
    return totalServiceIncome;
  }
  }
