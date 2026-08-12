import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../services/hive_service.dart';
import 'bill_history_screen.dart';
import 'billing_screen.dart';
import 'product_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String userEmail;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box productBox = HiveService.getProductBox();
  final Box billBox = HiveService.getBillBox();

  int totalProducts = 0;
  int totalBills = 0;
  int totalCustomers = 0;
  int lowStock = 0;
  int outOfStock = 0;
  double revenue = 0;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadDashboard();
  }

  void loadDashboard() {
    totalProducts = productBox.length;
    totalBills = billBox.length;

    revenue = 0;
    totalCustomers = 0;
    lowStock = 0;
    outOfStock = 0;

    final Set<String> customers = {};

    for (var bill in billBox.values) {
      final data = Map<String, dynamic>.from(bill);

      revenue += (data["total"] ?? 0).toDouble();

      final customer =
          (data["customerName"] ?? "").toString().trim();

      if (customer.isNotEmpty) {
        customers.add(customer);
      }
    }

    totalCustomers = customers.length;

    for (var product in productBox.values) {
      final data = Map<String, dynamic>.from(product);

      final qty = data["quantity"] ?? 0;

      if (qty == 0) {
        outOfStock++;
      } else if (qty <= 5) {
        lowStock++;
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> openPage(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );

    loadDashboard();
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        title: const Text(
          "BillEase",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF009688),
                    Color(0xFF26A69A),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.teal.withOpacity(0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [

                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      "assets/images/logo.png",
                      width: 55,
                      height: 55,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [

                        const Text(
                          "Welcome Back 👋",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          widget.userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          widget.userEmail,
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Dashboard Overview",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),
                        Row(
              children: [
                Expanded(
                  child: dashboardCard(
                    "Products",
                    "$totalProducts",
                    Icons.inventory_2_rounded,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: dashboardCard(
                    "Bills",
                    "$totalBills",
                    Icons.receipt_long_rounded,
                    Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: dashboardCard(
                    "Revenue",
                    "₹${revenue.toStringAsFixed(2)}",
                    Icons.currency_rupee_rounded,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: dashboardCard(
                    "Customers",
                    "$totalCustomers",
                    Icons.people_alt_rounded,
                    Colors.purple,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: dashboardCard(
                    "Low Stock",
                    "$lowStock",
                    Icons.warning_amber_rounded,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: dashboardCard(
                    "Out of Stock",
                    "$outOfStock",
                    Icons.cancel_rounded,
                    Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              "Quick Actions",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.95,
              children: [
                menuCard(
                  "Products",
                  Icons.inventory_2_rounded,
                  Colors.green,
                  () => openPage(
                    const ProductScreen(),
                  ),
                ),
                menuCard(
                  "Billing",
                  Icons.shopping_cart_checkout_rounded,
                  Colors.blue,
                  () => openPage(
                    const BillingScreen(),
                  ),
                ),
                menuCard(
                  "Bill History",
                  Icons.history_rounded,
                  Colors.orange,
                  () => openPage(
                    const BillHistoryScreen(),
                  ),
                ),
                menuCard(
                  "Profile",
                  Icons.person_rounded,
                  Colors.purple,
                  () => openPage(
                    ProfileScreen(
                      userName: widget.userName,
                      userEmail: widget.userEmail,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
    Widget dashboardCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 5,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget menuCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Card(
        elevation: 5,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(
                  icon,
                  size: 32,
                  color: color,
                ),
              ),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Open",
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}