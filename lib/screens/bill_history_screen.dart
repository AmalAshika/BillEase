import 'package:flutter/material.dart';

import '../services/hive_service.dart';
import 'bill_details_screen.dart';

class BillHistoryScreen extends StatefulWidget {
  const BillHistoryScreen({super.key});

  @override
  State<BillHistoryScreen> createState() =>
      _BillHistoryScreenState();
}

class _BillHistoryScreenState
    extends State<BillHistoryScreen> {
  final billBox = HiveService.getBillBox();

  List<Map<String, dynamic>> bills = [];
  List<Map<String, dynamic>> filteredBills = [];

  @override
  void initState() {
    super.initState();
    loadBills();
  }

  void loadBills() {
    bills = billBox.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    filteredBills = List.from(bills);

    setState(() {});
  }

  void searchBills(String value) {
    setState(() {
      filteredBills = bills.where((bill) {
        final query = value.toLowerCase();

        return (bill["customerName"] ?? "")
                .toString()
                .toLowerCase()
                .contains(query) ||
            (bill["phoneNumber"] ?? "")
                .toString()
                .toLowerCase()
                .contains(query) ||
            (bill["billNo"] ?? "")
                .toString()
                .toLowerCase()
                .contains(query);
      }).toList();
    });
  }

  void deleteBill(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Bill"),
        content: const Text(
          "Are you sure you want to delete this bill?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              int originalIndex =
                  bills.indexOf(filteredBills[index]);

              billBox.deleteAt(originalIndex);

              Navigator.pop(context);

              loadBills();
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bill History"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              decoration: const InputDecoration(
                hintText:
                    "Search by Customer, Phone or Bill No",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: searchBills,
            ),
          ),

          Expanded(
            child: filteredBills.isEmpty
                ? const Center(
                    child: Text(
                      "No Bills Found",
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredBills.length,
                    itemBuilder: (context, index) {
                      final bill = filteredBills[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        elevation: 4,
                        child: ListTile(
                          leading: const CircleAvatar(
                            child:
                                Icon(Icons.receipt_long),
                          ),
                          title: Text(
                            "Bill #${bill["billNo"]}",
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Customer : ${bill["customerName"]}",
                              ),
                              Text(
                                "Phone : ${bill["phoneNumber"]}",
                              ),
                              Text(
                                "₹${bill["total"]}",
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == "view") {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BillDetailsScreen(
                                      bill: bill,
                                    ),
                                  ),
                                );
                              } else if (value ==
                                  "delete") {
                                deleteBill(index);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: "view",
                                child: Text(
                                    "View Details"),
                              ),
                              const PopupMenuItem(
                                value: "delete",
                                child: Text(
                                    "Delete Bill"),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    BillDetailsScreen(
                                  bill: bill,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}