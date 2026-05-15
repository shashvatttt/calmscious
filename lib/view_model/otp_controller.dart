import 'dart:async';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../data/network/api_provider.dart';
import '../res/routes/routes_name.dart';

class OtpController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final storage = GetStorage();
  
  final List<TextEditingController> otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());
  
  final RxInt timerCount = 60.obs;
  Timer? _timer;
  
  late String mobile;
  late String? selectedRole;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    mobile = Get.arguments?['mobile'] ?? 'xxxxxx4056';
    selectedRole = Get.arguments?['role'];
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
      // Bypass logic for test number
      if (mobile == '1111111111' && otp == '111111') {
        storage.write('accessToken', 'mock_access_token');
        storage.write('refreshToken', 'mock_refresh_token');
        storage.write('onboardingFlow', 'GOALS');
        _navigateBasedOnFlow('GOALS');
        return;
      }

      isLoading.value = true;
      try {
        final dio.Response response = await _apiProvider.verifyOtp(mobile, otp);
        if (response.statusCode == 200 && (response.data['success'] == true || response.data['statusCode'] == 200 || response.data['statusCode'] == 201)) {
          final data = response.data['data'];
          storage.write('accessToken', data['accessToken']);
          storage.write('refreshToken', data['refreshToken']);
          storage.write('onboardingFlow', data['onboardingFlow']);
          storage.write('userRole', 'USER');

          _navigateBasedOnFlow(data['onboardingFlow']);
        } else {
          Get.snackbar("Error", response.data['message'] ?? "OTP verification failed");
        }
      } catch (e) {
        if (e is dio.DioException) {
          Get.snackbar("Error", e.response?.data['message'] ?? "Verification failed");
        } else {
          Get.snackbar("Error", "Something went wrong. Please try again.");
        }
      } finally {
        isLoading.value = false;
      }
    } else {
      Get.snackbar("Error", "Please enter the complete 6-digit OTP");
    }
  }

  void _navigateBasedOnFlow(String flow) {
    if (selectedRole == 'DOCTOR') {
      Get.offAllNamed(RouteName.doctorDashboardScreen);
    } else if (selectedRole == 'USER') {
      if (flow == 'GOALS') {
        Get.offAllNamed(RouteName.goalSelectionScreen);
      } else if (flow == 'PROFILE') {
        Get.offAllNamed(RouteName.profileSetupScreen);
      } else {
        Get.offAllNamed(RouteName.homeScreen);
      }
    } else {
      // Fallback for cases where no manual role was selected
      Get.offAllNamed(RouteName.roleSelectionScreen, arguments: {'onboardingFlow': flow});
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
