import 'dart:async';
import 'package:get/get.dart';
import '../data/network/api_provider.dart';

class SessionDetailsController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  // Use dynamic appointment ID from arguments
  final RxString appointmentId = "".obs;
  
  final RxBool isLoading = false.obs;
  final RxString clientName = "Patient".obs;
  final RxString focusArea = "Mental Health Session".obs;
  final RxString duration = "30 mins".obs;
  final RxString specificFocus = "Mindfulness".obs;
  final RxString clientImage = "https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=1887&auto=format&fit=crop".obs;
  final RxString meetLink = "".obs;

  // AI Processing & Polling Phase II
  final RxString status = "".obs;
  final RxBool isProcessingAI = false.obs;
  DateTime? _endTime;
  Timer? _pollingTimer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      appointmentId.value = args.toString();
      fetchDetails();
      fetchDetails();
    }
  }

  @override
  void onClose() {
    _pollingTimer?.cancel();
    super.onClose();
  }

  Future<void> fetchDetails({bool isPolling = false}) async {
    if (appointmentId.value.isEmpty) return;
    
    if (!isPolling) isLoading.value = true;
    try {
      final response = await _apiProvider.getAppointmentDetails(appointmentId.value);
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        // final data = response.data['data'];
        
        status.value = data['status'] ?? "";
        meetLink.value = data['meetLink'] ?? "";
        
        if (data['endTime'] != null) {
          _endTime = DateTime.tryParse(data['endTime']);
        }
        
        if (data['userId'] != null) {
           clientName.value = data['userId']['name'] ?? "Patient";
        } else if (data['patientName'] != null) {
           clientName.value = data['patientName'];
        }
        
        focusArea.value = data['serviceName'] ?? "General Session";
        specificFocus.value = data['problemDescription'] ?? "Wellness";
        // Duration is typically fixed or handled by slot logic
        
        _checkStatusAndPoll();
      }
    } catch (e) {
      print("Error fetching appointment details: $e");
    } finally {
      if (!isPolling) isLoading.value = false;
    }
  }

  void _checkStatusAndPoll() {
    final now = DateTime.now().toUtc();
    final isPastEnd = _endTime != null && now.isAfter(_endTime!);
    
    // Processing if explicitly processing OR past end time but still confirmed
    isProcessingAI.value = status.value == "PROCESSING" || 
                           (status.value == "CONFIRMED" && isPastEnd);
                           
    if (isProcessingAI.value && _pollingTimer == null) {
      _pollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
        fetchDetails(isPolling: true);
        if (status.value == "COMPLETED" || status.value == "FAILED") {
          timer.cancel();
          _pollingTimer = null;
          isProcessingAI.value = false;
        }
      });
    } else if (!isProcessingAI.value && _pollingTimer != null) {
      _pollingTimer?.cancel();
      _pollingTimer = null;
    }
  }

  // Mock data for recent visits (Keeping for UI, can be expanded to real API later)
  final List<Map<String, dynamic>> recentVisits = [
    {
      'title': 'Deep Reflection Session',
      'date': 'Monday, Oct 24',
      'time': '10:30 AM',
      'icon': 'calendar_today_outlined',
    },
    {
      'title': 'Anxiety Management',
      'date': 'Thursday, Oct 20',
      'time': '03:00 PM',
      'icon': 'spa_outlined',
    },
    {
      'title': 'Initial Consultation',
      'date': 'Monday, Oct 17',
      'time': '09:00 AM',
      'icon': 'eco_outlined',
    },
  ];
}
