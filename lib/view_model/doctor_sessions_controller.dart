import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../data/network/api_provider.dart';

class DoctorSessionsController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  // All sessions split by action-required status
  final RxList<Map<String, dynamic>> pendingReviewSessions =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> finalizedSessions =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> upcomingSessions =
      <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchSessions();
  }

  Future<void> fetchSessions() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await _apiProvider.getDoctorAppointments();
      if (response.statusCode == 200 && response.data != null) {
        final raw = response.data['data'] as List<dynamic>? ?? [];

        final now = DateTime.now();
        List<Map<String, dynamic>> pending = [];
        List<Map<String, dynamic>> finalized = [];
        List<Map<String, dynamic>> upcoming = [];

        for (final item in raw) {
          final apt = item as Map<String, dynamic>;
          final status = (apt['status'] as String? ?? '').toUpperCase();
          final startTimeStr = apt['startTime'] as String? ?? '';

          DateTime? startTime;
          try {
            if (startTimeStr.isNotEmpty) {
              startTime = DateTime.parse(startTimeStr).toLocal();
            }
          } catch (_) {}

          String patientName = 'Patient';
          if (apt['userId'] is Map) {
            patientName = apt['userId']['name'] ?? 'Patient';
          } else if (apt['patientName'] != null) {
            patientName = apt['patientName'];
          }

          final formattedDate = startTime != null
              ? DateFormat('EEE, MMM d').format(startTime)
              : 'Unknown Date';
          final formattedTime = startTime != null
              ? DateFormat('hh:mm a').format(startTime)
              : '-';

          final sessionMap = {
            'id': apt['_id'] ?? '',
            'patientName': patientName,
            'date': formattedDate,
            'time': formattedTime,
            'status': status,
            'serviceName': apt['serviceName'] ?? 'Therapy Session',
            'meetLink': apt['meetLink'],
            'startTime': startTime,
          };

          if (status == 'COMPLETED' || status == 'REVIEW') {
            pending.add(sessionMap);
          } else if (status == 'FINALIZED') {
            finalized.add(sessionMap);
          } else if (status == 'CANCELLED') {
            // Ignore cancelled sessions
          } else if (startTime != null && startTime.isAfter(now)) {
            upcoming.add(sessionMap);
          } else if (startTime != null && startTime.isBefore(now)) {
            // Past sessions that are CONFIRMED but await AI processing
            pending.add(sessionMap);
          }
        }

        // Sort: pending newest first (most recent history), finalized newest first
        pending.sort((a, b) {
          final aT = a['startTime'] as DateTime?;
          final bT = b['startTime'] as DateTime?;
          if (aT == null || bT == null) return 0;
          return bT.compareTo(aT);
        });
        finalized.sort((a, b) {
          final aT = a['startTime'] as DateTime?;
          final bT = b['startTime'] as DateTime?;
          if (aT == null || bT == null) return 0;
          return bT.compareTo(aT);
        });
        upcoming.sort((a, b) {
          final aT = a['startTime'] as DateTime?;
          final bT = b['startTime'] as DateTime?;
          if (aT == null || bT == null) return 0;
          return aT.compareTo(bT);
        });

        pendingReviewSessions.value = pending;
        finalizedSessions.value = finalized;
        upcomingSessions.value = upcoming;
      } else {
        errorMessage.value = 'Failed to load sessions.';
      }
    } catch (e) {
      errorMessage.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refresh() => fetchSessions();
}
