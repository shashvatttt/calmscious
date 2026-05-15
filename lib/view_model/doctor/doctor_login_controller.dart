import 'dart:async';
import 'package:calmscious/data/network/api_provider.dart';
import 'package:calmscious/data/services/google_auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../res/routes/routes_name.dart';

class DoctorLoginController extends GetxController {
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();
  
  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;
  
  final storage = GetStorage();

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void signInWithGoogle() async {
    isLoading.value = true;
    try {
      final account = await GoogleAuthService.signIn();
      if (account == null) {
        isLoading.value = false;
        return;
      }

      final auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null) {
        Get.snackbar("Error", "Could not retrieve ID Token from Google");
        return;
      }

      final ApiProvider apiProvider = Get.find<ApiProvider>();
      final response = await apiProvider.googleLogin(idToken, 'DOCTOR');

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        
        // Save tokens
        storage.write('accessToken', data['accessToken']);
        storage.write('refreshToken', data['refreshToken']);
        
        if (data['user'] != null) {
          storage.write('userRole', data['user']['role']);
          storage.write('userId', data['user']['_id']);
        }

        Get.snackbar("Success", "Login successful");
        Get.offAllNamed(RouteName.doctorDashboardScreen);
      } else if (response.statusCode == 403) {
         final errorData = response.data;
         if (errorData['code'] == 'APPROVAL_PENDING') {
           Get.toNamed(RouteName.approvalPendingScreen);
         } else {
           Get.snackbar("Access Denied", errorData['message'] ?? "Approval pending or access restricted");
         }
      } else {
        Get.snackbar("Error", response.data['message'] ?? "Google Login failed");
      }
    } catch (e) {
      Get.snackbar("Error", "Google Login failed: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void onLogin() async {
    String identifier = identifierController.text.trim();
    String password = passwordController.text.trim();

    if (identifier.isEmpty) {
      Get.snackbar("Error", "Please enter your Email or Professional ID");
      return;
    }

    if (password.isEmpty) {
      Get.snackbar("Error", "Please enter your password");
      return;
    }

    isLoading.value = true;
    try {
      final ApiProvider apiProvider = Get.find<ApiProvider>();
      final response = await apiProvider.login(identifier, password);
      
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        
        // Save tokens
        storage.write('accessToken', data['accessToken']);
        storage.write('refreshToken', data['refreshToken']);
        
        // Save user info if needed
        if (data['user'] != null) {
          storage.write('userRole', data['user']['role']);
          storage.write('userId', data['user']['_id']);
        }

        Get.snackbar("Success", "Login successful");
        Get.offAllNamed(RouteName.doctorDashboardScreen);
      } else {
        Get.snackbar("Error", response.data['message'] ?? "Invalid credentials");
      }
    } catch (e) {
      Get.snackbar("Error", "Login failed. Please check your credentials.");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    identifierController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
