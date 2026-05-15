import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/network/api_provider.dart';
import '../data/services/google_auth_service.dart';
import '../res/routes/routes_name.dart';

class AuthController extends GetxController {
  final storage = GetStorage();
  final RxBool isLoading = false.obs;

  void continueWithOtp() {
    Get.toNamed(RouteName.roleSelectionScreen);
  }

  void showGoogleRoleSelection() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Continue with Google",
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xff1a1c1e),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Select your account type to proceed",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xff44474e),
              ),
            ),
            const SizedBox(height: 20),
            _buildRoleOption(
              "Login as User", 
              "Explore courses and book sessions", 
              Icons.person_outline, 
              () {
                Get.back();
                signInWithGoogle('USER');
              }
            ),
            const SizedBox(height: 15),
            _buildRoleOption(
              "Login as Doctor", 
              "Manage patients and hosted sessions", 
              Icons.medical_services_outlined, 
              () {
                Get.back();
                signInWithGoogle('DOCTOR');
              }
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildRoleOption(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xff91dce0).withOpacity(0.5), width: 1.5),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xff004d4d).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xff004d4d), size: 24),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void signInWithGoogle(String role) async {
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
      final response = await apiProvider.googleLogin(idToken, role);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        
        storage.write('accessToken', data['accessToken']);
        storage.write('refreshToken', data['refreshToken']);
        
        if (data['user'] != null) {
          storage.write('userRole', data['user']['role']);
          storage.write('userId', data['user']['_id']);
        }

        Get.snackbar("Success", "Login successful");
        
        if (role == 'DOCTOR') {
          Get.offAllNamed(RouteName.doctorDashboardScreen);
        } else {
          Get.offAllNamed(RouteName.homeScreen);
        }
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
}
