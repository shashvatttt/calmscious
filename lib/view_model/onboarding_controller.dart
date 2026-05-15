import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../res/assets/image_assets.dart';
import '../res/routes/routes_name.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentIndex = 0.obs;

  final List<OnboardingModel> onboardingPages = [
    OnboardingModel(
      image: ImageAssets.onboarding1,
      title: "Find Your Inner Stillness",
      description: "Begin your journey toward mental clarity. Take a moment to breathe, let go of daily stress, and reconnect with your true self through guided mindfulness",
    ),
    OnboardingModel(
      image: ImageAssets.onboarding2,
      title: "Nature & Soundscapes",
      description: "Immerse yourself in the restorative power of nature. From gentle ocean waves to mountain echoes, find the perfect soundscape to soothe your mind and enhance focus.",
    ),
    OnboardingModel(
      image: ImageAssets.onboarding3,
      title: "Movement & Balance",
      description: "Restore your energy with intentional movement. Explore simple yoga and stretching routines designed to balance your body and uplift your spirit every day.",
    ),
  ];

  bool _isTransitioning = false;

  void next() async {
    if (_isTransitioning) return;
    
    if (currentIndex.value < onboardingPages.length - 1) {
      _isTransitioning = true;
      await pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
      _isTransitioning = false;
    } else {
      Get.offAllNamed(RouteName.authScreen);
    }
  }

  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}

class OnboardingModel {
  final String image;
  final String title;
  final String description;

  OnboardingModel({
    required this.image,
    required this.title,
    required this.description,
  });
}
