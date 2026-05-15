import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/network/api_provider.dart';

class AllCoursesController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final searchController = TextEditingController();
  final RxInt selectedTab = 0.obs;

  final List<String> tabs = ["Popular", "Newest", "Beginner"];

  final RxList<Map<String, String>> courses = <Map<String, String>>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCourses();
  }

  void fetchCourses() async {
    isLoading.value = true;
    try {
      final dio.Response response = await apiProvider.getCourses();
      if (response.statusCode == 200 && response.data['data'] != null) {
        final List<dynamic> data = response.data['data'];
        courses.value = data.map((item) => {
          '_id': item['_id']?.toString() ?? '',
          'title': item['title']?.toString() ?? 'Course Title',
          'description': item['description']?.toString() ?? 'No description available.',
          'category': 'COGNITIVE • ZENNESS', // default fallback
          'duration': item['duration']?.toString() ?? '15 MIN',
          'image': item['thumbnail']?.toString() ?? 'https://picsum.photos/400/250?random=11',
          'adminPrice': item['adminPrice']?.toString() ?? '0',
          'doctorPrice': item['doctorPrice']?.toString() ?? '0',
        }).toList();
      } else {
        Get.snackbar("Error", "Failed to fetch courses");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong while fetching courses");
    } finally {
      isLoading.value = false;
    }
  }

  void onTabSelected(int index) {
    selectedTab.value = index;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
