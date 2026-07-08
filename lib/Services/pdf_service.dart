import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class PdfService {
  static Future<void> generateBillPdf(Map<String, dynamic> bill) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text("INVOICE",
                    style: pw.TextStyle(fontSize: 30, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text("Invoice Number: ${bill['invoiceNumber'] ?? 'N/A'}"),
              pw.Text("Date: ${bill['date'] ?? 'N/A'}"),
              pw.SizedBox(height: 10),
              pw.Text("Customer Name: ${bill['customerName'] ?? 'N/A'}"),
              pw.Text("Phone: ${bill['phone'] ?? 'N/A'}"),
              pw.SizedBox(height: 20),
              // You can iterate over items if you store them as a list
              pw.Text("Grand Total: Rs. ${bill['grandTotal'] ?? '0.0'}",
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
            ],
          );
        },
      ),
    );

    // Save and Open
    final output = await getTemporaryDirectory();
    final file = File("${output.path}/invoice_${bill['invoiceNumber'] ?? 'bill'}.pdf");
    await file.writeAsBytes(await pdf.save());

    await OpenFile.open(file.path);
  }
}