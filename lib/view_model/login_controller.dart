import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/network/api_provider.dart';
import '../res/routes/routes_name.dart';

class LoginController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final mobileController = TextEditingController();
  final RxBool isLoading = false.obs;

  void onContinue() async {
    String mobile = mobileController.text.trim();
    if (mobile.length == 10) {
      if (mobile == '1111111111') {
        // Bypass for test number
        Get.toNamed(RouteName.otpScreen, arguments: {'mobile': mobile, 'role': 'USER'});
        return;
      }
      isLoading.value = true;
      try {
        final dio.Response response = await _apiProvider.sendOtp(mobile);
        if (response.statusCode == 200 && (response.data['success'] == true || response.data['statusCode'] == 200 || response.data['statusCode'] == 201)) {
          Get.toNamed(RouteName.otpScreen, arguments: {'mobile': mobile, 'role': 'USER'});
        } else {
          Get.snackbar("Error", response.data['message'] ?? "Failed to send OTP");
        }
      } catch (e) {
        if (e is dio.DioException) {
          Get.snackbar("Error", e.response?.data['message'] ?? "Network error occurred");
        } else {
          Get.snackbar("Error", "Something went wrong. Please try again.");
        }
      } finally {
        isLoading.value = false;
      }
    } else {
       Get.snackbar("Error", "Please enter a valid 10-digit mobile number");
    }
  }

  @override
  void onClose() {
    mobileController.dispose();
    super.onClose();
  }
}
