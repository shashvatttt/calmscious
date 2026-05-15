import 'dart:async';
import 'package:calmscious/data/network/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../res/routes/routes_name.dart';

class DoctorOtpController extends GetxController {
  final List<TextEditingController> otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());
  
  final RxInt timerCount = 60.obs;
  Timer? _timer;
  
  late String mobile;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    mobile = Get.arguments?['mobile'] ?? 'xxxxxx4056';
    startTimer();
  }

  void startTimer() {
    timerCount.value = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timerCount.value > 0) {
        timerCount.value--;
      } else {
        _timer?.cancel();
      }
    });
  }

  void onOtpChanged(String value, int index) {
    if (value.length == 1 && index < 5) {
      focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }
  }

  void verifyOtp() async {
    String otp = otpControllers.map((controller) => controller.text).join();
    
    if (otp.length == 6) {
      isLoading.value = true;
      try {
        final ApiProvider apiProvider = Get.find<ApiProvider>();
        final response = await apiProvider.verifyOtp(mobile, otp);
        
        if (response.statusCode == 200 && (response.data['success'] == true || response.data['statusCode'] == 200 || response.data['statusCode'] == 201)) {
          // Store token if needed
          if (response.data['data'] != null) {
            final data = response.data['data'];
            apiProvider.storage.write('accessToken', data['accessToken']);
            apiProvider.storage.write('refreshToken', data['refreshToken']);
            apiProvider.storage.write('onboardingFlow', data['onboardingFlow']);
            apiProvider.storage.write('userRole', 'DOCTOR');
          }
          Get.offAllNamed(RouteName.doctorDashboardScreen);
        } else {
          Get.snackbar("Error", response.data['message'] ?? "Verification failed");
        }
      } catch (e) {
        Get.snackbar("Error", "Invalid OTP or network issue");
      } finally {
        isLoading.value = false;
      }
    } else {
      Get.snackbar("Error", "Please enter the complete 6-digit OTP");
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    for (var controller in otpControllers) {
      controller.dispose();
    }
    for (var node in focusNodes) {
      node.dispose();
    }
    super.onClose();
  }
}
