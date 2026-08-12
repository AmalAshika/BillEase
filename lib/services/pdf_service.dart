import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  static Future<void> generateBill(
      Map<String, dynamic> bill) async {
    final pdf = pw.Document();

    final items = (bill["items"] as List? ?? [])
        .map(
          (item) => Map<String, dynamic>.from(item),
        )
        .toList();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment:
                pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  "BILLEASE",
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 20),

              pw.Text(
                "Bill No : ${bill["billNo"]}",
                style: const pw.TextStyle(fontSize: 16),
              ),
              pw.Text(
                "Customer : ${bill["customerName"]}",
                style: const pw.TextStyle(fontSize: 16),
              ),
              pw.Text(
                "Phone : ${bill["phoneNumber"]}",
                style: const pw.TextStyle(fontSize: 16),
              ),
              pw.Text(
                "Date : ${bill["date"]}",
                style: const pw.TextStyle(fontSize: 16),
              ),

              pw.SizedBox(height: 15),

              pw.Divider(),

              pw.Text(
                "Purchased Products",
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 10),

              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding:
                            const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          "Product",
                          style: pw.TextStyle(
                            fontWeight:
                                pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding:
                            const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          "Qty",
                          style: pw.TextStyle(
                            fontWeight:
                                pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding:
                            const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          "Price",
                          style: pw.TextStyle(
                            fontWeight:
                                pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  ...items.map(
                    (item) => pw.TableRow(
                      children: [
                        pw.Padding(
                          padding:
                              const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            item["name"].toString(),
                          ),
                        ),
                        pw.Padding(
                          padding:
                              const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            item["quantity"].toString(),
                          ),
                        ),
                        pw.Padding(
                          padding:
                              const pw.EdgeInsets.all(8),
                         child: pw.Text("Rs. ${item["price"]}"),
                          ),
                        
                      ],
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 20),

              pw.Align(
                alignment:
                    pw.Alignment.centerRight,
                child: pw.Text(
                  "Total : Rs.${bill["total"]}",
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight:
                        pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 30),

              pw.Center(
                child: pw.Text(
                  "Thank You for Choosing BillEase!",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight:
                        pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }
}