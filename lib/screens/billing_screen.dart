import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/product.dart';
import '../models/bill.dart';
import '../services/hive_service.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final Box productBox = HiveService.getProductBox();
  final Box billBox = HiveService.getBillBox();

  final customerController = TextEditingController();
  final phoneController = TextEditingController();
  final searchController = TextEditingController();

  List<Product> products = [];
  List<Product> filteredProducts = [];

  List<Map<String, dynamic>> cart = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  void loadProducts() {
    products = productBox.values
        .map((e) => Product.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    filteredProducts = List.from(products);

    setState(() {});
  }

  void searchProducts(String value) {
    setState(() {
      filteredProducts = products.where((product) {
        return product.name
                .toLowerCase()
                .contains(value.toLowerCase()) ||
            product.id
                .toLowerCase()
                .contains(value.toLowerCase()) ||
            product.category
                .toLowerCase()
                .contains(value.toLowerCase());
      }).toList();
    });
  }

  void addToCart(Product product) {
    if (product.quantity == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Product Out of Stock"),
        ),
      );
      return;
    }

    int index = cart.indexWhere(
      (item) => item["product"].id == product.id,
    );

    setState(() {
      if (index == -1) {
        cart.add({
          "product": product,
          "qty": 1,
        });
      } else {
        if (cart[index]["qty"] < product.quantity) {
          cart[index]["qty"]++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Not enough stock"),
            ),
          );
        }
      }
    });
  }

  void increaseQty(int index) {
    Product product = cart[index]["product"];

    if (cart[index]["qty"] < product.quantity) {
      setState(() {
        cart[index]["qty"]++;
      });
    }
  }

  void decreaseQty(int index) {
    setState(() {
      if (cart[index]["qty"] > 1) {
        cart[index]["qty"]--;
      } else {
        cart.removeAt(index);
      }
    });
  }

  double get totalAmount {
    double total = 0;

    for (var item in cart) {
      Product product = item["product"];
      int qty = item["qty"];

      total += product.price * qty;
    }

    return total;
  }
    void generateBill() {
    if (customerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter customer name"),
        ),
      );
      return;
    }

    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Cart is empty"),
        ),
      );
      return;
    }

    List<Map<String, dynamic>> billItems = [];

    for (var item in cart) {
      Product product = item["product"];
      int qty = item["qty"];

      billItems.add({
        "id": product.id,
        "name": product.name,
        "price": product.price,
        "quantity": qty,
        "category": product.category,
      });

      // Update stock in Hive
      int productIndex = products.indexWhere(
        (p) => p.id == product.id,
      );

      if (productIndex != -1) {
        Product updatedProduct = Product(
          id: product.id,
          name: product.name,
          price: product.price,
          quantity: product.quantity - qty,
          category: product.category,
        );

        productBox.putAt(
          productIndex,
          updatedProduct.toMap(),
        );
      }
    }

    Bill bill = Bill(
      billNo: DateTime.now().millisecondsSinceEpoch.toString(),
      customerName: customerController.text.trim(),
      phoneNumber: phoneController.text.trim(),
      date: DateTime.now().toString(),
      total: totalAmount,
      items: billItems,
    );

    billBox.add(bill.toMap());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Bill Generated Successfully"),
      ),
    );

    setState(() {
      cart.clear();
      customerController.clear();
      phoneController.clear();
    });

    loadProducts();
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Billing"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: customerController,
              decoration: const InputDecoration(
                labelText: "Customer Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone Number",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: "Search Product",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: searchProducts,
            ),

            const SizedBox(height: 15),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Available Products",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              flex: 2,
              child: ListView.builder(
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];

                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.inventory),
                      ),
                      title: Text(product.name),
                      subtitle: Text(
                        "₹${product.price} | Stock: ${product.quantity}",
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => addToCart(product),
                        child: const Text("Add"),
                      ),
                    ),
                  );
                },
              ),
            ),

            const Divider(thickness: 1),

            const Text(
              "Cart",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            Expanded(
              flex: 2,
              child: cart.isEmpty
                  ? const Center(
                      child: Text("No Items Added"),
                    )
                  : ListView.builder(
                      itemCount: cart.length,
                      itemBuilder: (context, index) {
                        Product product = cart[index]["product"];
                        int qty = cart[index]["qty"];

                        return Card(
                          child: ListTile(
                            title: Text(product.name),
                            subtitle: Text(
                              "₹${product.price} x $qty = ₹${(product.price * qty).toStringAsFixed(2)}",
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle),
                                  onPressed: () =>
                                      decreaseQty(index),
                                ),
                                Text(
                                  qty.toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle),
                                  onPressed: () =>
                                      increaseQty(index),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 10),

            Text(
              "Total : ₹${totalAmount.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: generateBill,
                child: const Text(
                  "Generate Bill",
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}