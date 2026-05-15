import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FiltersController extends GetxController {
  // Categories
  final List<String> categories = ["All", "Meditation", "Breathwork", "Yoga", "Cognitive", "Sleep"];
  final RxInt selectedCategory = 0.obs;

  // Duration
  final List<String> durations = ["Under 15 mins", "15 - 30 mins", "30 - 60 mins", "60+ mins"];
  final RxInt selectedDuration = 1.obs; // Default to 15-30 mins

  // Experience Level
  final List<Map<String, dynamic>> experienceLevels = [
    {'label': 'Beginner', 'icon': Icons.explore_outlined},
    {'label': 'Intermediate', 'icon': Icons.waves_rounded},
    {'label': 'Advanced', 'icon': Icons.terrain_outlined},
    {'label': 'Masterclass', 'icon': Icons.star_outline_rounded},
  ];
  final RxInt selectedExperience = 3.obs; // Default to Masterclass

  // Sort By
  final List<String> sortOptions = ["Popularity", "Newest", "Duration (Short to Long)"];
  final RxInt selectedSort = 1.obs; // Default to Newest

  void selectCategory(int index) => selectedCategory.value = index;
  void selectDuration(int index) => selectedDuration.value = index;
  void selectExperience(int index) => selectedExperience.value = index;
  void selectSort(int index) => selectedSort.value = index;

  void applyFilters() {
    // Logic to apply and go back
    Get.back();
  }
}
