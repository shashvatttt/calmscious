import 'package:get/get.dart';
import '../data/network/api_provider.dart';
import '../res/routes/routes_name.dart';

class DoctorModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String status;
  final String? image;
  final String specialty;
  final double fee;

  DoctorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    this.image,
    this.specialty = 'Professional Counselor',
    this.fee = 1500.0,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? 'Dr. Unknown',
      email: json['email'] ?? '',
      role: json['role'] ?? 'DOCTOR',
      status: json['status'] ?? 'APPROVED',
      image: json['image'] ?? 'https://plus.unsplash.com/premium_photo-1661764878654-3d0fc2eefcca?q=80&w=1887&auto=format&fit=crop',
      fee: (json['fee'] as num?)?.toDouble() ?? 1500.0,
    );
  }
}

class DoctorSelectionController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  
  final RxList<DoctorModel> doctors = <DoctorModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  
  // Passed from previous screen
  final String serviceName = Get.arguments?['serviceName'] ?? "Session";

  @override
  void onInit() {
    super.onInit();
    fetchDoctors();
  }

  Future<void> fetchDoctors() async {
    isLoading.value = true;
    error.value = '';
    try {
      final response = await _apiProvider.getDoctors();
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data['data'] ?? [];
        doctors.value = data.map((json) => DoctorModel.fromJson(json)).toList();
      } else {
        error.value = response.data['message'] ?? "Failed to fetch doctors";
      }
    } catch (e) {
      error.value = "Error: $e";
    } finally {
      isLoading.value = false;
    }
  }

  void onDoctorSelected(DoctorModel doctor) {
    Get.toNamed(RouteName.bookSessionScreen, arguments: {
      'serviceName': serviceName,
      'doctorId': doctor.id,
      'doctorName': doctor.name,
      'doctorFee': doctor.fee,
    });
  }

  void onBack() {
    Get.back();
  }
}
