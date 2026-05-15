import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../data/network/api_provider.dart';
import '../res/routes/routes_name.dart';

class ProfileSetupController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  
  final nameController = TextEditingController();
  final dobController = TextEditingController();
  final RxString selectedGender = 'Male'.obs;
  final RxBool isLoading = false.obs;
  
  DateTime? selectedDate;

  void onContinue() async {
    String name = nameController.text.trim();

    if (name.isNotEmpty && selectedDate != null) {
      isLoading.value = true;
      try {
        // API expects yyyy-mm-dd
        String formattedDob = DateFormat('yyyy-MM-dd').format(selectedDate!);
        
        final dio.Response response = await _apiProvider.updateProfile({
          'name': name,
          'dateOfBirth': formattedDob,
          'gender': selectedGender.value,
        });

        if (response.statusCode == 200 && (response.data['success'] == true || response.data['statusCode'] == 200 || response.data['statusCode'] == 201)) {
          Get.offAllNamed(RouteName.homeScreen);
        } else {
          Get.snackbar("Error", response.data['message'] ?? "Failed to complete profile");
        }
      } catch (e) {
        if (e is dio.DioException) {
          Get.snackbar("Error", e.response?.data['message'] ?? "Profile update failed");
        } else {
          Get.snackbar("Error", "Something went wrong. Please try again.");
        }
      } finally {
        isLoading.value = false;
      }
    } else {
      Get.snackbar("Required Fields", "Please enter your name and date of birth to continue.");
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    dobController.dispose();
    super.onClose();
  }
}
