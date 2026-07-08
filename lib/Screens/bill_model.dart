class BillModel {
  final String customerName;
  final String customerPhone;
  final String vehicleModel;
  final String complaint;
  final List<Map<String, dynamic>> items;
  final double serviceCost;
  final double grandTotal;

  BillModel({
    required this.customerName,
    required this.customerPhone,
    required this.vehicleModel,
    required this.complaint,
    required this.items,
    required this.serviceCost,
    required this.grandTotal,
  });
}