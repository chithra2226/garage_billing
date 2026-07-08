import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garage_billing/Models/garage_profile.dart';
import '../services/storage_service.dart';
import 'customer_screen.dart';
import 'history_screen.dart'; // Ensure the path is correct
import 'customer_dashboard_screen.dart'; // Make sure this matches your filename
import 'income_management_screen.dart'; // Ensure this points to your new file

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}


class _DashboardScreenState extends State<DashboardScreen> {
GarageProfile? profile;
int billCount = 0;
double totalIncome = 0.0;

@override
void initState() {
super.initState();
loadProfile();
loadStats();
}

Future<void> loadProfile() async {
final data = await StorageService.getProfile();
setState(() => profile = data);
}

// In DashboardScreen.dart, update your loadStats:
  Future<void> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    // Call the new method we just created
    double serviceIncome = await StorageService.getTotalServiceIncome();

    setState(() {
      totalIncome = serviceIncome; // Now showing only service costs
      billCount = prefs.getInt('bill_count') ?? 0;
    });

    debugPrint("Dashboard refreshed: $billCount bills, Service Income: ₹$totalIncome");
  }
void openNewBill() async {
await Navigator.push(
context,
MaterialPageRoute(builder: (_) => const CustomerScreen()),
);
loadStats();
}

void openComingSoon(String title) {
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$title coming soon")));
}

@override
void didChangeDependencies() {
super.didChangeDependencies();
loadStats();
}

@override
Widget build(BuildContext context) {
return Scaffold(
body: profile == null
? const Center(child: CircularProgressIndicator())
: Container(
decoration: const BoxDecoration(
gradient: LinearGradient(
colors: [Colors.deepPurple, Colors.blueAccent],
begin: Alignment.topLeft,
end: Alignment.bottomRight,
),
),
child: SafeArea(
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
CircleAvatar(
radius: 30,
backgroundImage: profile!.logoPath.isNotEmpty ? FileImage(File(profile!.logoPath)) : null,
child: profile!.logoPath.isEmpty ? const Icon(Icons.build, size: 30) : null,
),
const SizedBox(width: 12),
Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(profile!.garageName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
Text("Owner: ${profile!.ownerName}", style: const TextStyle(color: Colors.white70)),
],
),
],
),
const SizedBox(height: 20),
Row(
children: [
_statCard("Total Bills", "$billCount", Colors.orangeAccent, Icons.receipt_long),
const SizedBox(width: 12),
  _statCard(
      "total service income", // Changed from "Total Income"
      "₹${totalIncome.toStringAsFixed(0)}",
      Colors.tealAccent.shade700,
      Icons.currency_rupee
  ),
],
),
const SizedBox(height: 20),
const Text("Quick Actions", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
const SizedBox(height: 20),
Expanded(
child:GridView.count(
  crossAxisCount: 2,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  children: [
    // 1. New Bill
    actionCard(Icons.receipt, "New Bill", Colors.orange, openNewBill),

    // 2. Customers
    actionCard(
      Icons.people,
      "Customers",
      Colors.green,
          () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CustomerDashboardScreen()),
        );
        loadStats();
      },
    ),

    // 3. History
    actionCard(
      Icons.history,
      "History",
      Colors.blue,
          () async {
        // 1. Navigate and wait for user to return
        await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HistoryScreen())
        );

        // 2. Refresh the dashboard immediately upon return
        await loadStats();
      },
    ),

    // 4. Income Management (Correctly placed as its own card)
    actionCard(
      Icons.account_balance_wallet,
      "Income Management",
      Colors.purple,
          () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const IncomeManagementScreen()),
        );
        loadStats();
      },
    ),
  ],
),
),
],
),
),
),
),
);
}

Widget _statCard(String title, String value, Color color, IconData icon) {
return Expanded(
child: Container(
padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
decoration: BoxDecoration(
color: color,
borderRadius: BorderRadius.circular(20),
boxShadow: [
BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 5)),
  ],
),
child: Column(
children: [
Icon(icon, color: Colors.white, size: 28),
const SizedBox(height: 10),
Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
const SizedBox(height: 5),
Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
],
),
),
);
}

Widget actionCard(IconData icon, String title, Color color, VoidCallback onTap) {
return InkWell(
onTap: onTap,
child: Container(
decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(icon, size: 40, color: color),
const SizedBox(height: 10),
Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
],
),
),
);
}
}