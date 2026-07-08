import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:garage_billing/Screens/payment_qr_screen.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../Services/storage_service.dart';
import 'package:share_plus/share_plus.dart';

import 'dashboard_screen.dart';


class BillPreviewScreen extends StatefulWidget {
  final Map<String, dynamic> invoiceData;
  const BillPreviewScreen({super.key, required this.invoiceData});

  @override
  State<BillPreviewScreen> createState() => _BillPreviewScreenState();
}

class _BillPreviewScreenState extends State<BillPreviewScreen> {

  Future<Uint8List> generatePdf() async {
    final pdf = pw.Document();
    final data = widget.invoiceData;
    final List items = data['items'] ?? [];
    final profile = await StorageService.getProfile();

    final logoData = await rootBundle.load('assets/logo.png');
    final carData = await rootBundle.load('assets/car.png');

    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());
    final carImage = pw.MemoryImage(carData.buffer.asUint8List());

    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        // WRAP EVERYTHING IN THIS BORDERED CONTAINER
        return pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.black, width: 2.0),
          ),
          padding: const pw.EdgeInsets.all(15),
          child: pw.Column(children: [
            // --- YOUR EXISTING HEADER REMAINS UNCHANGED ---
            pw.Container(
              height: 100,
              color: PdfColors.red700,
              padding: const pw.EdgeInsets.symmetric(horizontal: 20),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Image(logoImage, width: 60),
                  pw.Text(
                    profile?.garageName.toUpperCase() ?? "AP MOTORS",
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Image(carImage, width: 125


                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // --- YOUR EXISTING BODY ---
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  border: pw.Border.all(color: PdfColors.grey600, width: 1.5),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5))),
              child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                        child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text("GARAGE INFO",
                                  style: pw.TextStyle(
                                      fontWeight: pw.FontWeight.bold,
                                      color: PdfColor.fromInt(0xD32F2F))),
                              pw.Text("Owner: ${profile?.ownerName ?? 'N/A'}"),
                              pw.Text("Ph: ${profile?.phone ?? 'N/A'}"),
                              pw.Text("Email: ${profile?.email ?? 'N/A'}"),
                              pw.Text("Address: ${profile?.address ?? 'N/A'}"),
                            ])),
                    pw.Expanded(
                        child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text("INV #: ${data['invoiceNumber'] ?? 'N/A'}",
                                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                              pw.Text("Date: ${data['date'] ?? 'N/A'}"),
                              pw.Text("Customer: ${data['customerName'] ?? 'N/A'}"),
                              pw.Text("Mobile: ${data['customerPhone'] ?? 'N/A'}"),
                              pw.Text("Vehicle: ${data['vehicleModel'] ?? 'N/A'}"),
                              pw.Text("Complaint: ${data['complaint'] ?? 'N/A'}"),
                            ])),
                  ]),
            ),
            pw.SizedBox(height: 10),

            pw.TableHelper.fromTextArray(
              headers: ['ITEM', 'QTY', 'PRICE', 'TOTAL'],
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.red700),
              cellAlignment: pw.Alignment.center,
              data: items
                  .map((i) => [
                i['name'],
                i['qty'].toString(),
                "Rs. ${i['price']}",
                "Rs. ${i['total']}"
              ])
                  .toList(),
              border: pw.TableBorder.all(color: PdfColors.grey900),
            ),

            pw.SizedBox(height: 15),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(color: PdfColors.red50,
                  border: pw.Border.all(color: PdfColors.grey400, width: 1.5),
                  borderRadius:  pw.BorderRadius.all(pw.Radius.circular(5)),
        ),

              child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                              "Spare Parts Subtotal: Rs. ${(data['grandTotal'] - (data['serviceCost'] ?? 0)).toStringAsFixed(2)}"),
                          pw.Text(
                              "Service Cost: Rs. ${(data['serviceCost'] ?? 0).toStringAsFixed(2)}"),
                          pw.Divider(color: PdfColors.red700),
                          pw.Text("GRAND TOTAL: Rs. ${data['grandTotal']}",
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 16,
                                  color: PdfColors.red900)),
                        ]),
                  ]),
            ),

            pw.SizedBox(height: 30),
            pw.Column(
              children: [
                pw.Text("Scan to Pay", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                pw.Container(
                  width: 120,
                  height: 120,
                  child: pw.BarcodeWidget(
                    barcode: pw.Barcode.qrCode(),
                    data: Uri(
                      scheme: 'upi',
                      host: 'pay',
                      queryParameters: {
                        'pa': "sakthicva7210@oksbi",
                        'am': data['grandTotal'].toStringAsFixed(2),
                        'cu': 'INR',
                        'tn': 'GaragePayment',
                      },
                    ).toString(),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Stack(
                  alignment: pw.Alignment.center,
                  children: [
                    pw.Positioned(
                      top: 2,
                      left: 2,
                      child: pw.Text(
                        profile?.welcomeQuote ?? "Drive Safe, Ride Happy!",
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey300,
                          fontStyle: pw.FontStyle.italic,
                        ),
                      ),
                    ),
                    pw.Text(
                      profile?.welcomeQuote ?? "Drive Safe, Ride Happy!",
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey800,
                        fontStyle: pw.FontStyle.italic,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ],
                ),
              ],
            ),
          ]),
        );
      },
    ));
    return await pdf.save(enableEventLoopBalancing: true);
  }
  void onShareBill() async {
    final pdfBytes = await generatePdf();
    if (!mounted) return;

    final xFile = XFile.fromData(
      pdfBytes,
      name: 'invoice_${widget.invoiceData['invoiceNumber'] ?? 'bill'}.pdf',
      mimeType: 'application/pdf',
    );

    await Share.shareXFiles([xFile], text: 'Here is your invoice.');
    if (!mounted) return;

    // SINGLE SAVE CALL: Use this for both sharing and saving
    await StorageService.saveBill({
      ...widget.invoiceData,
      'vehicleModel': widget.invoiceData['vehicleModel'],
      'complaints': widget.invoiceData['complaint'],
      'serviceCost': widget.invoiceData['serviceCost'] ?? 0.0,
      'invoiceDate': widget.invoiceData['date'],
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Bill saved and Stats updated!")),
    );
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }
  void finalizeAndGoHome() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final history = await StorageService.getHistory();
      bool exists = history.any((b) => b['invoiceNumber'] == widget.invoiceData['invoiceNumber']);

      if (!exists) {
        await StorageService.saveBill({
          ...widget.invoiceData,
          'vehicleModel': widget.invoiceData['vehicleModel'],
          'complaints': widget.invoiceData['complaint'],
          'serviceCost': widget.invoiceData['serviceCost'] ?? 0.0,
          'invoiceDate': widget.invoiceData['date'],
        });
      }

      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog

      // --- CRITICAL FIX: CLEAR THE STACK ---
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bill Preview", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red[800],
        iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: const Icon(Icons.dashboard),
              onPressed: () {
                debugPrint("Navigating to Dashboard...");
                finalizeAndGoHome();
              },
              tooltip: 'Save & Exit',
            ),
            IconButton(
              icon: const Icon(Icons.qr_code_scanner),
              tooltip: 'Scan to Pay',
              onPressed: () {
                double grandTotal = (widget.invoiceData['grandTotal'] as num?)?.toDouble() ?? 0.0;

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PaymentQRScreen(
                        amount: grandTotal,
                        upiId: "sakthicva7210@oksbi" // Put your actual ID here
                    ),
                  ),
                );
              },
            ),





          // 3. Save & Exit

        ],
      ),
      body: PdfPreview(build: (format) => generatePdf()),
    );
  }
}