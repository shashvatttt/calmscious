import 'package:get_storage/get_storage.dart';
import '../res/routes/routes_name.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final storage = GetStorage();
  
  // Mock Data
  final String userName = "Rekha Gupta";
  // ... rest of data ...
  final String joinDate = "PRACTICING SINCE 2021";
  final String mindfulMinutes = "1,248";
  final String streakDays = "12 Days";
  final String sessionsCount = "84";

  final List<Map<String, String>> myCourses = [
    {
      "title": "Foundations of Calm",
      "image": "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?q=80&w=400",
      "progress": "0.75",
      "status": "ACTIVE",
    },
    {
      "title": "Deep Sleep",
      "image": "https://images.unsplash.com/photo-1511295742364-917e703358ce?q=80&w=400",
      "progress": "0.20",
      "status": "ACTIVE",
    },
  ];

  final List<Map<String, String>> recentSessions = [
    {
      "title": "Stress Release",
      "coach": "Dr. Neha",
      "date": "Sep 12, 10:00 AM",
      "icon": "waves",
    },
    {
      "title": "Morning Vitality",
      "coach": "Anshika S.",
      "date": "Sep 10, 08:30 AM",
      "icon": "wb_sunny_outlined",
    },
  ];

  void onCourseSelected() {
    Get.toNamed(RouteName.prescriptionScreen);
  }

  void onSessionsSelected() {
    Get.toNamed(RouteName.patientAppointmentsScreen);
  }

  void onSettings() {
    // Navigate to settings
  }

  void onLogout() {
    storage.erase();
    Get.offAllNamed(RouteName.roleSelectionScreen);
  }
}
