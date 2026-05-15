import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../res/assets/image_assets.dart';
import '../../view_model/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the splash controller
    Get.put(SplashController());

    return Scaffold(
      backgroundColor: const Color(0xfff0f8f9), // Very light background tint from the image
      body: Center(
        child: Image.asset(
          ImageAssets.splashLogo,
          width: 250, // Adjust size as needed
        ),
      ),
    );
  }
}
