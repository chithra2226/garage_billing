import 'package:flutter/material.dart';

class CustomerCard extends StatelessWidget {
  final Map<String, dynamic> customer;

  const CustomerCard({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    // Generate a unique color based on the customer's name hash
    final color = Colors.primaries[customer['name'].hashCode % Colors.primaries.length];
    final String name = customer['name'] ?? 'Unknown';
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Text(initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Phone: ${customer['phone'] ?? 'N/A'}"),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }
}