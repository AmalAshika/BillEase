import 'package:flutter/material.dart';

import '../services/pdf_service.dart';

class BillDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> bill;

  const BillDetailsScreen({
    super.key,
    required this.bill,
  });

  @override
  Widget build(BuildContext context) {
    final items = (bill["items"] as List? ?? [])
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bill Details"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Bill No : ${bill["billNo"]}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Customer : ${bill["customerName"]}",
              style: const TextStyle(fontSize: 17),
            ),

            const SizedBox(height: 5),

            Text(
              "Phone : ${bill["phoneNumber"]}",
              style: const TextStyle(fontSize: 17),
            ),

            const SizedBox(height: 5),

            Text(
              "Date : ${bill["date"]}",
              style: const TextStyle(fontSize: 17),
            ),

            const Divider(height: 35),

            const Text(
              "Purchased Products",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.shopping_bag),
                      title: Text(item["name"].toString()),
                      subtitle: Text(
                        "Qty : ${item["quantity"]}",
                      ),
                      trailing: Text(
                        "₹${item["price"]}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const Divider(),

            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "Total : ₹${bill["total"]}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                ),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text(
                  "Download / Print PDF Bill",
                  style: TextStyle(fontSize: 16),
                ),
                onPressed: () async {
                  await PdfService.generateBill(
                    Map<String, dynamic>.from(bill),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}