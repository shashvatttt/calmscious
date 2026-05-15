import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/ecommerce_models.dart';
import '../../data/network/api_provider.dart';

class RateGiftController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final RxInt selectedStars = 5.obs;
  final TextEditingController commentController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxBool isCheckingReview = false.obs;
  final RxBool hasReviewed = false.obs;
  final RxString existingReviewDate = ''.obs;
  
  Order? order;
  final RxString selectedProductId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is Order) {
      order = Get.arguments;
      if (order!.orderItems.isNotEmpty) {
        selectProduct(order!.orderItems[0].productId);
      }
    }
  }

  void selectStars(int count) {
    if (!hasReviewed.value) {
      selectedStars.value = count;
    }
  }

  void selectProduct(String id) {
    selectedProductId.value = id;
    _checkExistingReview(id);
  }

  Future<void> _checkExistingReview(String productId) async {
    try {
      isCheckingReview.value = true;
      hasReviewed.value = false;
      commentController.clear();
      selectedStars.value = 5;
      existingReviewDate.value = '';

      final response = await apiProvider.checkReview(productId);
      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (data['hasReviewed'] == true) {
          hasReviewed.value = true;
          final review = data['review'];
          selectedStars.value = review['rating'] ?? 5;
          commentController.text = review['comment'] ?? '';
          existingReviewDate.value = review['createdAt'] ?? '';
        }
      }
    } catch (e) {
      print("Failed to check review status: $e");
    } finally {
      isCheckingReview.value = false;
    }
  }

  Future<void> submitReview() async {
    if (selectedProductId.value.isEmpty) return;

    try {
      isLoading.value = true;
      final response = await apiProvider.createReview(
        productId: selectedProductId.value,
        rating: selectedStars.value,
        comment: commentController.text,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.back();
        Get.snackbar(
          "Success",
          "Thank you for sharing your experience!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? '';
      if (msg.contains('E11000 duplicate key error')) {
        Get.snackbar(
          "Already Reviewed",
          "You have already submitted a review for this product.",
          backgroundColor: const Color(0xfff59e0b),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar("Error", "Failed to submit review: ${e.response?.data?['message'] ?? e.message}");
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to submit review: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void onBack() {
    Get.back();
  }

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }
}
