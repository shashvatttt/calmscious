import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/doctor/doctor_login_controller.dart';

class DoctorLoginScreen extends StatelessWidget {
  const DoctorLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DoctorLoginController());

    return Scaffold(
      backgroundColor: const Color(0xfff0f8f9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 30),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            
            // Title
            Text(
              "Doctor Login",
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: const Color(0xff1a1c1e),
              ),
            ),
            
            const SizedBox(height: 15),
            
            // Subtitle
            Text(
              "Manage your practice and sessions. Enter your Email or Professional ID and password to login.",
              style: GoogleFonts.inter(
                fontSize: 16,
                color: const Color(0xff44474e).withOpacity(0.7),
                height: 1.4,
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Email / ID Field
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xffd7f3f5),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xff91dce0), width: 1.5),
              ),
              child: Center(
                child: TextField(
                  controller: controller.identifierController,
                  cursorColor: const Color(0xff004d4d),
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    color: const Color(0xff004d4d),
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: "Email or Professional ID",
                    hintStyle: GoogleFonts.inter(
                      color: const Color(0xff004d4d).withOpacity(0.5),
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 15),
            
            // Password Field
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xffd7f3f5),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xff91dce0), width: 1.5),
              ),
              child: Center(
                child: Obx(() => TextField(
                  controller: controller.passwordController,
                  obscureText: !controller.isPasswordVisible.value,
                  cursorColor: const Color(0xff004d4d),
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    color: const Color(0xff004d4d),
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: "Password",
                    hintStyle: GoogleFonts.inter(
                      color: const Color(0xff004d4d).withOpacity(0.5),
                      fontSize: 16,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isPasswordVisible.value 
                          ? Icons.visibility 
                          : Icons.visibility_off,
                        color: const Color(0xff004d4d),
                      ),
                      onPressed: () => controller.togglePasswordVisibility(),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.only(top: 15), // Align text with icon
                  ),
                )),
              ),
            ),
            
            const SizedBox(height: 25),
            
            // OR Divider
            Row(
              children: [
                Expanded(child: Divider(color: const Color(0xff004d4d).withOpacity(0.1))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    "OR",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xff004d4d).withOpacity(0.4),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: const Color(0xff004d4d).withOpacity(0.1))),
              ],
            ),
            
            const SizedBox(height: 25),

            // Google Login Button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: OutlinedButton(
                onPressed: () => controller.signInWithGoogle(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xff91dce0), width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  backgroundColor: Colors.white,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.network(
                      'https://www.gstatic.com/images/branding/product/1x/gsa_512dp.png', 
                      height: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "Continue with Google",
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xff004d4d),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),
            
            // Login Button
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: Obx(() => ElevatedButton(
                      onPressed: controller.isLoading.value ? null : () => controller.onLogin(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff004d4d),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 5,
                        shadowColor: Colors.black26,
                      ),
                      child: controller.isLoading.value
                        ? const SizedBox(height: 25, width: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(
                            "Login",
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                    )),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
