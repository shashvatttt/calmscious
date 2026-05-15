import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/login_controller.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());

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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              // Title
              Text(
                "Enter Your Mobile Number",
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff1a1c1e),
                ),
              ),
              
              const SizedBox(height: 15),
              
              // Subtitle
              Text(
                "Lets create or find your account. We'll send you a security code to verify that its really you.",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: const Color(0xff44474e).withOpacity(0.7),
                  height: 1.4,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Input Fields Row
              Row(
                children: [
                  // Country Code Picker (Mock)
                  Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xffd7f3f5),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xff91dce0), width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "+91",
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xff004d4d),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Flag
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: Image.network(
                            'https://flagcdn.com/w40/in.png',
                            width: 24,
                            height: 16,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.flag,
                              size: 16,
                              color: Color(0xff004d4d),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 15),
                  
                  // Mobile Number Input
                  Expanded(
                    child: Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xffd7f3f5),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: const Color(0xff91dce0), width: 1.5),
                      ),
                      child: Center(
                        child: TextField(
                          controller: controller.mobileController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          cursorColor: const Color(0xff004d4d),
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            color: const Color(0xff004d4d),
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: "Mobile no.",
                            counterText: "",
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
                  ),
                ],
              ),
              
              const SizedBox(height: 100), // Replacement for Spacer in ScrollView
              
              // Continue Button
              Padding(
                padding: const EdgeInsets.only(bottom: 40.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () => controller.onContinue(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff004d4d),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 5,
                      shadowColor: Colors.black26,
                    ),
                    child: Text(
                      "Continue",
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
