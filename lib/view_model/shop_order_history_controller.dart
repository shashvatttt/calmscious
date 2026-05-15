import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/ecommerce_models.dart';
import '../../data/network/api_provider.dart';

class ShopOrderHistoryController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final RxList<Order> orders = <Order>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxString selectedType = 'ACTIVE'.obs; // ACTIVE | COMPLETED | CANCELLED

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders({int? page, String? type}) async {
    try {
      isLoading.value = true;
      final response = await apiProvider.getMyOrders(
        page: page ?? currentPage.value,
        type: type ?? selectedType.value,
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        orders.value = (data['data'] as List)
            .map((e) => Order.fromJson(e))
            .toList();
        currentPage.value = data['page'];
        totalPages.value = data['totalPages'];
      }
    } catch (e) {
      print("Error fetching orders: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void changeType(String type) {
    selectedType.value = type;
    currentPage.value = 1;
    fetchOrders();
  }

  Future<void> cancelOrder(String id) async {
    try {
      final response = await apiProvider.cancelOrder(id);
      if (response.statusCode == 200 || response.statusCode == 204) {
        Get.snackbar(
          "Cancelled",
          "Order cancelled successfully.",
          backgroundColor: const Color(0xff004d4d),
          colorText: const Color(0xffffffff),
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 14,
        );
        fetchOrders();
      }
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Could not cancel order.';
      Get.rawSnackbar(
        messageText: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xffef4444),
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        snackPosition: SnackPosition.BOTTOM,
        icon: const Icon(Icons.error_outline_rounded, color: Colors.white),
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      Get.snackbar("Error", "Something went wrong. Please try again.");
    }
  }

  void onBack() {
    Get.back();
  }
}
