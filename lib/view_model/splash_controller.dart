import 'dart:async';
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../data/network/api_provider.dart';
import '../res/routes/routes_name.dart';

class SplashController extends GetxController {
  final storage = GetStorage();
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  @override
  void onInit() {
    super.onInit();
    _startTimer();
  }

  void _startTimer() {
    Timer(const Duration(seconds: 3), () async {
      final token = storage.read('accessToken');
      final role = storage.read('userRole');

      if (token != null) {
        if (role == 'DOCTOR') {
          Get.offAllNamed(RouteName.doctorDashboardScreen);
          return;
        }

        if (token == 'mock_access_token') {
          // Handle bypass token
          _navigateBasedOnFlow(storage.read('onboardingFlow') ?? 'GOALS');
          return;
        }

        try {
          final dio.Response response = await _apiProvider.getPatientProfile();
          if (response.statusCode == 200 && (response.data['success'] == true || response.data['statusCode'] == 200 || response.data['statusCode'] == 201)) {
            String flow = response.data['data']['flow'] ?? 'COMPLETED';
            _navigateBasedOnFlow(flow);
          } else {
            Get.offAllNamed(RouteName.onboardingScreen);
          }
        } catch (e) {
          String? storedFlow = storage.read('onboardingFlow');
          if (storedFlow != null) {
            _navigateBasedOnFlow(storedFlow);
          } else {
            Get.offAllNamed(RouteName.onboardingScreen);
          }
        }
      } else {
        Get.offAllNamed(RouteName.onboardingScreen);
      }
    });
  }

  void _navigateBasedOnFlow(String flow) {
    if (flow == 'GOALS') {
      Get.offAllNamed(RouteName.goalSelectionScreen);
    } else if (flow == 'PROFILE') {
      Get.offAllNamed(RouteName.profileSetupScreen);
    } else {
      Get.offAllNamed(RouteName.homeScreen);
    }
  }
}
