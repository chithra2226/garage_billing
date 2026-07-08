import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class IncomeManagementScreen extends StatefulWidget {
  const IncomeManagementScreen({super.key});

  @override
  State<IncomeManagementScreen> createState() => _IncomeManagementScreenState();
}

class _IncomeManagementScreenState extends State<IncomeManagementScreen> {
  List<Map<String, dynamic>> _billHistory = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await StorageService.getHistory();
    setState(() => _billHistory = data.reversed.toList()); // Newest first
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Income Management"),
        backgroundColor: Colors.purple,
      ),
      body: _billHistory.isEmpty
          ? const Center(child: Text("No records found"))
          : ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: _billHistory.length,
        itemBuilder: (context, index) {
          final bill = _billHistory[index];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: LinearGradient(
                  colors: [Colors.white, Colors.purple.shade50],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.purple.withValues(alpha: 0.2),
                  child: const Icon(Icons.receipt_long, color: Colors.purple),
                ),
                title: Text(
                  bill['customerName'] ?? 'Unknown',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("Vehicle: ${bill['vehicleModel'] ?? 'N/A'}\nDate: ${bill['invoiceDate'] ?? 'N/A'}"),
                trailing: Text(
                  "₹${bill['grandTotal'] ?? '0'}",
                  style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 16
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}