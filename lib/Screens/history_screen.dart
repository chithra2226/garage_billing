import 'package:flutter/material.dart';
import '../Services/storage_service.dart';
import 'bill_preview_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await StorageService.getHistory();
    if (mounted) {
      setState(() {
        _history = history.reversed.toList();
        _isLoading = false;
      });
    }
  }

  // New Delete logic added here
  void _confirmDelete(Map<String, dynamic> bill) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Bill"),
        content: const Text("Are you sure? This will remove the bill and update your stats."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              // 1. Perform the async operation
              await StorageService.deleteBill(bill);

              // 2. CHECK MOUNTED STATUS
              // If the widget was removed from the tree during the await,
              // 'mounted' will be false. Using 'if (!context.mounted) return;'
              // is the official Flutter 3.7+ way to satisfy the linter.
              if (!context.mounted) return;

              // 3. Now it is safe to use 'context'
              Navigator.pop(context); // Closes the dialog
              Navigator.pop(context, true); // Returns to Dashboard with success signal
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Bill History")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
          ? const Center(child: Text("No bills found"))
          : ListView.builder(
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final bill = _history[index];
          return ListTile(
            title: Text("Invoice: ${bill['invoiceNumber'] ?? 'N/A'}"),
            subtitle: Text("Customer: ${bill['customerName'] ?? 'N/A'} - Rs.${bill['grandTotal']}"),
            // Changed trailing to Row to show both PDF icon and Delete button
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.picture_as_pdf, color: Colors.red),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.grey),
                  onPressed: () => _confirmDelete(bill),
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BillPreviewScreen(invoiceData: bill),
                ),
              );
            },
          );
        },
      ),
    );
  }
}