import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../data/network/api_provider.dart';

class DoctorDashboardController extends GetxController {
  final RxString selectedTrendTab = 'MONTHS'.obs;
  
  final List<double> monthlyData = [30, 45, 80, 50, 65, 35, 55]; // Mock data for Jan to Jul
  final List<double> weeklyData = [60, 40, 70, 90, 55, 85, 30]; // Mock data for Week 1 to 7

  void setTrendTab(String tab) {
    selectedTrendTab.value = tab;
  }

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  final RxInt totalClients = 0.obs;
  final RxInt totalSessionsCount = 0.obs;
  final RxString userName = "Doctor".obs;

  final RxList<Map<String, dynamic>> upcomingSessions = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> recentSessions = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDoctorProfile();
    fetchAppointments();
  }

  Future<void> fetchDoctorProfile() async {
    try {
      final apiProvider = Get.find<ApiProvider>();
      final response = await apiProvider.getPatientProfile(); // Using patient profile as generic profile fetch
      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'];
        userName.value = data['user']['name'] ?? "Doctor";
      }
    } catch (e) {
      print("Error fetching doctor profile: $e");
    }
  }

  Future<void> fetchAppointments() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final apiProvider = Get.find<ApiProvider>();
      final response = await apiProvider.getDoctorAppointments();

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        
        totalSessionsCount.value = data.length;
        
        final now = DateTime.now();
        List<Map<String, dynamic>> upcoming = [];
        List<Map<String, dynamic>> recent = [];
        Set<String> uniqueClients = {};

        for (var item in data) {
          final apt = item as Map<String, dynamic>;
          
          if (apt['userId'] != null) {
            if (apt['userId'] is Map) {
              uniqueClients.add(apt['userId']['_id'] ?? '');
            } else {
              uniqueClients.add(apt['userId'].toString());
            }
          }

          final startTimeStr = apt['startTime'] as String? ?? '';
          final status = (apt['status'] as String?)?.toUpperCase() ?? '';

          bool isWaitingOnAI = status == 'PROCESSING';
          bool needsAction = status == 'COMPLETED' || status == 'REVIEW';
          bool isFinalized = status == 'FINALIZED';


          DateTime? startTime;
          try {
            if (startTimeStr.isNotEmpty) startTime = DateTime.parse(startTimeStr);
          } catch (e) {}

          // Fallback title to user id
          String title = apt['patientName'] ?? 'Patient Session';
          if (title == 'Patient Session' && apt['userId'] != null) {
            if (apt['userId'] is Map) {
              title = apt['userId']['name'] ?? 'Patient User';
            } else if (apt['userId'] is String) {
              title = 'Patient ID: ${(apt['userId'] as String).substring(0, 5)}';
            }
          }

          final formattedDate = startTime != null ? DateFormat('EEEE, MMM d').format(startTime) : 'Unknown Date';
          final formattedTime = startTime != null ? DateFormat('hh:mm a').format(startTime) : 'Unknown Time';

          final sessionMap = {
            'id': apt['_id'] ?? '',
            'title': title,
            'date': formattedDate,
            'time': formattedTime,
            'status': status,
            'duration': '30 mins',
            'rating': 5,
            'image': 'https://plus.unsplash.com/premium_photo-1661281397737-9b5d75b52beb?q=80&w=2070&auto=format&fit=crop',
            'meetLink': (apt['meetLink'] != null && apt['meetLink'].toString().isNotEmpty) ? apt['meetLink'].toString() : null,
            'isWaitingOnAI': isWaitingOnAI,
            'needsAction': needsAction,
            'isFinalized': isFinalized,
          };

          if (startTime != null && startTime.isAfter(now) && status != 'COMPLETED' && status != 'CANCELLED') {
            upcoming.add(sessionMap);
          } else {
            recent.add(sessionMap);
          }
        }

        upcomingSessions.value = upcoming;
        recentSessions.value = recent;
        totalClients.value = uniqueClients.length;

      } else {
        errorMessage.value = 'Failed to fetch sessions';
      }
    } catch (e) {
      errorMessage.value = 'Error loading sessions: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshDashboard() async {
    await fetchDoctorProfile();
    await fetchAppointments();
  }
}
