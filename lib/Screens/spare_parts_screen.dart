import 'package:flutter/material.dart';
import 'bill_preview_screen.dart';

class SparePartsScreen extends StatefulWidget {
  final String customerName;
  final String customerPhone;
  final String vehicleModel;
  final String complaint;

  const SparePartsScreen({
    super.key,
    required this.customerName,
    required this.customerPhone,
    required this.vehicleModel,
    required this.complaint,
  });

  @override
  State<SparePartsScreen> createState() => _SparePartsScreenState();
}

class _SparePartsScreenState extends State<SparePartsScreen> {
  final List<String> defaultItems = [
    "Engine Oil", "Brake Pad", "Air Filter", "Clutch Plate",
    "Coolant", "Spark Plug", "Battery", "Chain Kit", "Brake Oil"
  ];

  String? selectedItem;
  final qtyController = TextEditingController();
  final priceController = TextEditingController();
  final manualItemController = TextEditingController();
  final manualQtyController = TextEditingController();
  final manualPriceController = TextEditingController();
  final serviceController = TextEditingController();

  List<Map<String, dynamic>> cart = [];

  // --- Logic Methods ---
  void addItem(String name, int qty, double price) {
    if (name.isEmpty || qty <= 0 || price <= 0) return;
    setState(() {
      cart.add({"name": name, "qty": qty, "price": price, "total": qty * price});
    });
  }

  void addFromDropdown() {
    if (selectedItem == null) return;
    addItem(selectedItem!, int.tryParse(qtyController.text) ?? 0, double.tryParse(priceController.text) ?? 0);
    qtyController.clear();
    priceController.clear();
    setState(() => selectedItem = null);
  }

  void addManual() {
    addItem(manualItemController.text, int.tryParse(manualQtyController.text) ?? 0, double.tryParse(manualPriceController.text) ?? 0);
    manualItemController.clear();
    manualQtyController.clear();
    manualPriceController.clear();
  }

  void deleteItem(int index) => setState(() => cart.removeAt(index));

  double get itemsTotal => cart.fold(0, (sum, item) => sum + item["total"]);
  double get serviceCost => double.tryParse(serviceController.text) ?? 0;
  double get grandTotal => itemsTotal + serviceCost;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        title: const Text("Spare Parts Billing"),
        centerTitle: true,
        backgroundColor: const Color(0xFF111827),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _card([
              const Text("Select Spare Part", style: TextStyle(fontWeight: FontWeight.bold)),
              _dropdown(),
              _input(qtyController, "Quantity"),
              _input(priceController, "Price"),
              _button("ADD FROM LIST", Colors.blue),
            ]),
            const SizedBox(height: 15),
            _card([
              const Text("Manual Entry", style: TextStyle(fontWeight: FontWeight.bold)),
              _inputText(manualItemController, "Item Name"),
              _input(manualQtyController, "Quantity"),
              _input(manualPriceController, "Price"),
              _button("ADD MANUAL ITEM", Colors.orange),
            ]),
            const SizedBox(height: 20),
            const Text("Added Items", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cart.length,
              itemBuilder: (context, index) => Card(
                child: ListTile(
                  title: Text(cart[index]["name"], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${cart[index]["qty"]} × ₹${cart[index]["price"]}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("₹${cart[index]["total"]}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => deleteItem(index)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _card([
              const Text("Service Cost", style: TextStyle(fontWeight: FontWeight.bold)),
              TextField(
                controller: serviceController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(hintText: "Enter Service Cost"),
              ),
            ]),
            const SizedBox(height: 20),
            // Summary Container
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(15)),
              child: Text("Grand Total: ₹${grandTotal.toStringAsFixed(2)}",
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6D28D9), Color(0xFF8B5CF6)], // Purple to Violet
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Column(
                children: [
                  _summaryRow("Spare Parts:", "₹${itemsTotal.toStringAsFixed(2)}"),
                  const Divider(color: Colors.white24),
                  _summaryRow("Service Cost:", "₹${serviceCost.toStringAsFixed(2)}"),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: Colors.white),
                  ),
                  _summaryRow("GRAND TOTAL:", "₹${grandTotal.toStringAsFixed(2)}", isTotal: true),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Inside SparePartsScreen.dart, update your GENERATE BILL button:
            // Update your GENERATE BILL button like this:
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 55)
              ),
              // FIX: Enable button if cart is NOT empty OR serviceCost is greater than 0
              onPressed: (cart.isEmpty && serviceCost <= 0) ? null : () {
                String invoiceNo = "INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}";
                String date = "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}";

                Navigator.push(context, MaterialPageRoute(builder: (_) => BillPreviewScreen(invoiceData: {
                  "invoiceNumber": invoiceNo,
                  "date": date,
                  "customerName": widget.customerName,
                  "customerPhone": widget.customerPhone,
                  "vehicleModel": widget.vehicleModel,
                  "complaint": widget.complaint,
                  "items": cart,
                  "serviceCost": serviceCost,
                  "grandTotal": grandTotal,
                })));
              },
              child: const Text("GENERATE BILL", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---
  Widget _card(List<Widget> children) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children.map((c) => Padding(padding: const EdgeInsets.only(top: 8), child: c)).toList()));

  Widget _input(c, label) => TextField(controller: c, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: label));
  Widget _inputText(c, label) => TextField(controller: c, decoration: InputDecoration(labelText: label));
  Widget _dropdown() => DropdownButtonFormField<String>(
      value: selectedItem,
      items: defaultItems.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
      onChanged: (v) => setState(() => selectedItem = v),
      decoration: const InputDecoration(labelText: "Select Spare Part"));

  Widget _button(text, color) => ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: color),
      onPressed: text == "ADD FROM LIST" ? addFromDropdown : addManual, child: Text(text, style: const TextStyle(color: Colors.white)));
  Widget _summaryRow(String title, String value, {bool isTotal = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(color: Colors.white, fontSize: isTotal ? 20 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(color: Colors.white, fontSize: isTotal ? 20 : 16, fontWeight: FontWeight.bold)),
      ],
    ),
  );
}