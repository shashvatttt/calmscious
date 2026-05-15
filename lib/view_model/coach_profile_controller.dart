import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/network/api_provider.dart';
import '../res/routes/routes_name.dart';

class CoachProfileController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final storage = GetStorage();
  
  // ... rest of data ...

  final RxBool isLoading = true.obs;
  final RxString name = "Loading...".obs;
  final RxString bio = "Fetching doctor details...".obs;
  final RxString image = "https://ui-avatars.com/api/?name=Doctor&background=0D8ABC&color=fff".obs;
  final RxBool isGoogleLinked = false.obs;
  
  final RxString sessionDuration = "30 min".obs;
  final RxString sessionDays = "".obs;
  final RxString totalMins = "0".obs;
  final RxInt totalSessions = 0.obs;
  final RxDouble rating = 5.0.obs;

  final RxList<Map<String, dynamic>> sessions = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDoctorProfile();
    fetchDoctorStats();
  }

  Future<void> fetchDoctorProfile() async {
    isLoading.value = true;
    try {
      final response = await apiProvider.getProfile(); 
      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'];
        name.value = data['name'] ?? "Doctor Name";
        
        // Check Google Link Status
        final authProviders = data['authProviders'];
        if (authProviders != null && authProviders['google'] != null) {
          isGoogleLinked.value = authProviders['google']['isLinked'] ?? false;
        }
      }
    } catch (e) {
      print("Error fetching profile: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> linkGoogleCalendar() async {
    try {
      final response = await apiProvider.getGoogleLinkUrl();
      if (response.statusCode == 200 && response.data['data'] != null && response.data['data']['url'] != null) {
        final url = Uri.parse(response.data['data']['url']);
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
          Get.snackbar("Redirecting", "Opening Google sign-in...");
        } else {
          Get.snackbar("Error", "Could not launch linking URL");
        }
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch linking URL");
    }
  }

  Future<void> fetchDoctorStats() async {
    // This would ideally call a stats API. For now, we fetch appointments and calculate.
    try {
      final response = await apiProvider.getDoctorAppointments();
      if (response.statusCode == 200 && response.data['data'] != null) {
        final List<dynamic> apps = response.data['data'];
        totalSessions.value = apps.length;
        totalMins.value = (apps.length * 30).toString(); // Assuming 30 mins each
        
        List<Map<String, dynamic>> sessionList = [];
        for (var app in apps.take(3)) {
          final startTime = DateTime.tryParse(app['startTime'] ?? "");
          sessionList.add({
            'title': 'Session with ${app['patientName'] ?? "Patient"}',
            'schedule': startTime != null ? DateFormat('EEEE, MMM d • hh:mm a').format(startTime) : 'Upcoming',
            'image': 'https://plus.unsplash.com/premium_photo-1661664402693-37651c6c0397?q=80&w=2070&auto=format&fit=crop',
          });
        }
        sessions.value = sessionList;
      }
    } catch (e) {
      print("Error fetching stats: $e");
    }
  }

  void onLogout() {
    storage.erase();
    Get.offAllNamed(RouteName.roleSelectionScreen);
  }
}

