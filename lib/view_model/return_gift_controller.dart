import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/network/api_provider.dart';
import '../../data/models/ecommerce_models.dart';

class ReturnGiftController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final RxString selectedReason = "Defective item".obs;
  final RxString requestType = "REFUND".obs; // 'REFUND' or 'REPLACEMENT'
  final TextEditingController detailsController = TextEditingController();
  final RxBool isLoading = false.obs;
  
  Order? order;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is Order) {
      order = Get.arguments;
    }
  }

  void selectReason(String reason) {
    selectedReason.value = reason;
  }

  Future<void> submitReturn() async {
    if (order == null) return;

    try {
      isLoading.value = true;
      // Using initiateRefund which takes requestType as defined in the updated contract
      final response = await apiProvider.initiateRefund(
        order!.id,
        selectedReason.value + (detailsController.text.isNotEmpty ? " - ${detailsController.text}" : ""),
        requestType: requestType.value,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.back();
        Get.snackbar(
          "Success",
          "Return request submitted successfully. We will review it shortly.",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to submit return request: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void onBack() {
    Get.back();
  }

  @override
  void onClose() {
    detailsController.dispose();
    super.onClose();
  }
}
