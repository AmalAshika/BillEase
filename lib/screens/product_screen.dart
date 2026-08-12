import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/product.dart';
import '../services/hive_service.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final Box productBox = HiveService.getProductBox();

  final idController = TextEditingController();
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final quantityController = TextEditingController();
  final categoryController = TextEditingController();

  List<Product> products = [];
  List<Product> filteredProducts = [];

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

  void searchProduct(String value) {
    setState(() {
      filteredProducts = products.where((product) {
        final query = value.toLowerCase();

        return product.name.toLowerCase().contains(query) ||
            product.id.toLowerCase().contains(query) ||
            product.category.toLowerCase().contains(query);
      }).toList();
    });
  }

  void clearControllers() {
    idController.clear();
    nameController.clear();
    priceController.clear();
    quantityController.clear();
    categoryController.clear();
  }

  bool validateFields() {
    if (idController.text.trim().isEmpty ||
        nameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        quantityController.text.trim().isEmpty ||
        categoryController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields"),
        ),
      );
      return false;
    }

    return true;
  }
    void addProduct() {
    if (!validateFields()) return;

    Product product = Product(
      id: idController.text.trim(),
      name: nameController.text.trim(),
      price: double.tryParse(priceController.text) ?? 0,
      quantity: int.tryParse(quantityController.text) ?? 0,
      category: categoryController.text.trim(),
    );

    productBox.add(product.toMap());

    Navigator.pop(context);
    loadProducts();
  }

  void deleteProduct(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Product"),
        content: const Text(
          "Are you sure you want to delete this product?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              productBox.deleteAt(index);
              Navigator.pop(context);
              loadProducts();
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void showAddDialog() {
    clearControllers();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Product"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: idController,
                decoration: const InputDecoration(
                  labelText: "Product ID",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Product Name",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Price",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Stock Quantity",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: "Category",
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: addProduct,
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void editProduct(int index) {
    Product product = products[index];

    idController.text = product.id;
    nameController.text = product.name;
    priceController.text = product.price.toString();
    quantityController.text = product.quantity.toString();
    categoryController.text = product.category;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Product"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: idController,
                decoration: const InputDecoration(
                  labelText: "Product ID",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Product Name",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Price",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Stock Quantity",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: "Category",
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (!validateFields()) return;

              Product updated = Product(
                id: idController.text.trim(),
                name: nameController.text.trim(),
                price: double.tryParse(priceController.text) ?? 0,
                quantity: int.tryParse(quantityController.text) ?? 0,
                category: categoryController.text.trim(),
              );

              productBox.putAt(index, updated.toMap());

              Navigator.pop(context);
              loadProducts();
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: "Search by Name, ID or Category",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: searchProduct,
            ),

            const SizedBox(height: 15),

            Expanded(
              child: filteredProducts.isEmpty
                  ? const Center(
                      child: Text(
                        "No Products Available",
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        final originalIndex =
                            products.indexOf(product);

                        Color stockColor = Colors.green;
                        String stockText = "In Stock";

                        if (product.quantity == 0) {
                          stockColor = Colors.red;
                          stockText = "Out of Stock";
                        } else if (product.quantity <= 5) {
                          stockColor = Colors.orange;
                          stockText = "Low Stock";
                        }

                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.inventory),
                            ),

                            title: Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text("ID : ${product.id}"),
                                Text("Category : ${product.category}"),
                                Text(
                                  "Price : ₹${product.price.toStringAsFixed(2)}",
                                ),
                                Text(
                                  "Stock : ${product.quantity}",
                                ),

                                const SizedBox(height: 5),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: stockColor,
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    stockText,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            isThreeLine: true,

                            onTap: () {
                              editProduct(originalIndex);
                            },

                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                deleteProduct(originalIndex);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        onPressed: showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}