import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/network/api_provider.dart';
import '../res/routes/routes_name.dart';

class GoalSelectionController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  
  final List<GoalModel> goals = [
    GoalModel(
      title: "Build Self\nEsteem",
      icon: Icons.water_drop_outlined,
      bgIcon: Icons.water_drop_outlined,
    ),
    GoalModel(
      title: "Reduce\nStress",
      icon: Icons.self_improvement,
      bgIcon: Icons.self_improvement,
    ),
    GoalModel(
      title: "Motivate\nyourself",
      icon: Icons.directions_run,
      bgIcon: Icons.directions_run,
    ),
    GoalModel(
      title: "Better\nSleep",
      icon: Icons.nights_stay_outlined,
      bgIcon: Icons.nights_stay_outlined,
    ),
  ];

  final RxList<int> selectedIndices = <int>[].obs;
  final RxBool isLoading = false.obs;

  void toggleSelection(int index) {
    if (selectedIndices.contains(index)) {
      selectedIndices.remove(index);
    } else {
      selectedIndices.add(index);
    }
  }

  void onContinue() async {
    if (selectedIndices.isNotEmpty) {
      isLoading.value = true;
      try {
        List<String> selectedGoals = selectedIndices.map((index) => goals[index].title.replaceAll('\n', ' ')).toList();
        final dio.Response response = await _apiProvider.updateGoals(selectedGoals);
        
        if (response.statusCode == 200 && (response.data['success'] == true || response.data['statusCode'] == 200 || response.data['statusCode'] == 201)) {
          Get.toNamed(RouteName.profileSetupScreen);
        } else {
          Get.snackbar("Error", response.data['message'] ?? "Failed to update goals");
        }
      } catch (e) {
        if (e is dio.DioException) {
          Get.snackbar("Error", e.response?.data['message'] ?? "Update failed");
        } else {
          Get.snackbar("Error", "Something went wrong. Please try again.");
        }
      } finally {
        isLoading.value = false;
      }
    } else {
      Get.snackbar("Notice", "Please select at least one goal to personalize your experience.");
    }
  }
}

class GoalModel {
  final String title;
  final IconData icon;
  final IconData bgIcon;

  GoalModel({required this.title, required this.icon, required this.bgIcon});
}
