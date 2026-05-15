import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../res/routes/routes_name.dart';

class ServiceModel {
  final String title;
  final String category;
  final IconData icon;
  final Color color;

  ServiceModel({
    required this.title,
    required this.category,
    required this.icon,
    required this.color,
  });
}

class SelectServiceController extends GetxController {
  final List<ServiceModel> services = [
    ServiceModel(
      title: "Depression",
      category: "SUPPORT",
      icon: Icons.cloud_outlined,
      color: const Color(0xffd1f5f9),
    ),
    ServiceModel(
      title: "Anxiety",
      category: "CALM",
      icon: Icons.air,
      color: const Color(0xffd1f5f9),
    ),
    ServiceModel(
      title: "Breakup",
      category: "HEALING",
      icon: Icons.heart_broken_outlined,
      color: const Color(0xffd1f5f9),
    ),
    ServiceModel(
      title: "Relationship",
      category: "CONNECTION",
      icon: Icons.groups_outlined,
      color: const Color(0xffd1f5f9),
    ),
    ServiceModel(
      title: "Meditation",
      category: "FOCUS",
      icon: Icons.self_improvement,
      color: const Color(0xffd1f5f9),
    ),
    ServiceModel(
      title: "Counseling",
      category: "GUIDANCE",
      icon: Icons.psychology_outlined,
      color: const Color(0xffd1f5f9),
    ),
  ];

  void onServiceSelected(ServiceModel service) {
    Get.toNamed(RouteName.doctorSelectionScreen, arguments: {'serviceName': service.title});
  }

  void onBack() {
    Get.back();
  }
}
