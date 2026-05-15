import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import '../../data/network/api_provider.dart';

class DoctorCourseController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final RxBool isLoading = false.obs;
  final RxList<Map<String, dynamic>> myCourses = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyCourses();
  }

  Future<void> fetchMyCourses() async {
    isLoading.value = true;
    try {
      final response = await apiProvider.getMyCourses();
      if (response.statusCode == 200 && response.data['data'] != null) {
        myCourses.value = List<Map<String, dynamic>>.from(response.data['data']);
      }
    } catch (e) {
      print("Error fetching my courses: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createNewCourse({
    required String title,
    required String description,
    required double price,
    required String duration,
  }) async {
    isLoading.value = true;
    try {
      final data = {
        "title": title,
        "description": description,
        "doctorPrice": price,
        "duration": duration,
      };
      final response = await apiProvider.createCourse(data);
      if (response.statusCode == 201) {
        Get.snackbar("Success", "Course created successfully and is pending approval");
        fetchMyCourses();
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to create course");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addSection({
    required String courseId,
    required String title,
    required int order,
  }) async {
    isLoading.value = true;
    try {
      final data = {
        "title": title,
        "order": order,
      };
      final response = await apiProvider.createSection(courseId, data);
      if (response.statusCode == 201) {
        Get.snackbar("Success", "Section added successfully");
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to add section");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadLecture({
    required String courseId,
    required String sectionId,
    required String title,
    required String videoPath,
    required int order,
  }) async {
    isLoading.value = true;
    try {
      final formData = dio.FormData.fromMap({
        'title': title,
        'order': order,
        'video': await dio.MultipartFile.fromFile(videoPath),
      });
      
      final response = await apiProvider.addLecture(courseId, sectionId, formData);
      if (response.statusCode == 201) {
        Get.snackbar("Success", "Lecture uploaded and is being processed");
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to upload lecture: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
