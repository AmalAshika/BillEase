import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String productBox = "products";
  static const String billBox = "bills";
  static const String userBox = "users";

  static Future<void> init() async {
    await Hive.initFlutter();

    await Hive.openBox(productBox);
    await Hive.openBox(billBox);
    await Hive.openBox(userBox);
  }

  static Box getProductBox() {
    return Hive.box(productBox);
  }

  static Box getBillBox() {
    return Hive.box(billBox);
  }

  static Box getUserBox() {
    return Hive.box(userBox);
  }
}