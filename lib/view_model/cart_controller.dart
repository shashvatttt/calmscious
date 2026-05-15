import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/ecommerce_models.dart';
import '../../res/routes/routes_name.dart';
import '../../data/network/api_provider.dart';

class CartItem {
  final Product? product;
  final ProductVariant? variant;
  final String? bookId;
  final String? type; // HARDCOPY or DIGITAL
  final String? _title;
  final String? _details;
  final String? _image;
  final double? _price;
  RxInt quantity;

  CartItem({
    this.product,
    this.variant,
    this.bookId,
    this.type,
    String? title,
    String? details,
    String? image,
    double? price,
    int initialQuantity = 1,
  }) : _title = title,
       _details = details,
       _image = image,
       _price = price,
       quantity = initialQuantity.obs;

  double get price => _price ?? variant?.price ?? product?.price ?? 0.0;
  String get title => _title ?? product?.name ?? "Book";
  String get image => _image ?? (product?.images.isNotEmpty == true ? product!.images[0] : '');
  String get details => _details ?? variant?.name ?? "";
}

class CartController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final RxList<CartItem> cartItems = <CartItem>[].obs;
  final RxBool isProcessing = false.obs;

  double get subtotal => cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity.value));
  double get tax => subtotal * 0.08;
  double get shipping => 0.0;
  double get total => subtotal + tax + shipping;

  void addItem(dynamic productOrItem, [ProductVariant? variant]) {
    if (productOrItem is CartItem) {
      cartItems.add(productOrItem);
      Get.snackbar("Success", "Added to your curation");
      return;
    }

    if (productOrItem is Product) {
      int index = cartItems.indexWhere((i) => i.product?.id == productOrItem.id && i.variant?.name == variant?.name);
      if (index != -1) {
        cartItems[index].quantity.value++;
      } else {
        cartItems.add(CartItem(product: productOrItem, variant: variant));
      }
      Get.snackbar("Success", "Added to your curation");
    }
  }

  void increment(int index) {
    cartItems[index].quantity.value++;
  }

  void decrement(int index) {
    if (cartItems[index].quantity.value > 1) {
      cartItems[index].quantity.value--;
    } else {
      cartItems.removeAt(index);
    }
  }

  void removeItem(int index) {
    cartItems.removeAt(index);
  }

  void clearCart() {
    cartItems.clear();
  }

  Future<void> checkout(Map<String, dynamic> address, String shippingMethod) async {
    if (cartItems.isEmpty) return;

    try {
      isProcessing.value = true;
      
      // Premium loading state overlay
      Get.dialog(
        const Center(child: CircularProgressIndicator(color: Color(0xff004d4d))),
        barrierDismissible: false,
      );

      final items = cartItems.map((e) => {
        'productId': e.product?.id,
        'quantity': e.quantity.value,
        'variant': e.variant?.name,
      }).toList();

      final response = await apiProvider.createOrder({
        'items': items,
        'address': address,
        'shippingMethod': shippingMethod,
      });

      Get.back(); // Close loading dialog

      if (response.statusCode == 201 || response.statusCode == 200) {
        final orderId = response.data['data']?['orderId'] as String?;
        clearCart();
        Get.offNamed(RouteName.paymentSuccessScreen, arguments: {'mongoId': orderId});
      } else {
        _showPremiumError(response.data['message'] ?? "Checkout could not be completed.");
      }
    } catch (e) {
      Get.back(); // Close loading dialog if open
      _showPremiumError("A ritual interruption occurred. Please try again.");
      print("Checkout error: $e");
    } finally {
      isProcessing.value = false;
    }
  }

  void _showPremiumError(String message) {
    Get.rawSnackbar(
      messageText: Text(
        message,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      backgroundColor: const Color(0xffef4444),
      margin: const EdgeInsets.all(20),
      borderRadius: 15,
      snackPosition: SnackPosition.TOP,
      icon: const Icon(Icons.error_outline_rounded, color: Colors.white),
      duration: const Duration(seconds: 4),
    );
  }
}
