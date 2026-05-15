import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import '../data/network/api_provider.dart';

class TranscriptionController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  
  final RxList<Map<String, dynamic>> messages = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = true.obs;
  final RxString error = "".obs;

  late String appointmentId;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      appointmentId = Get.arguments.toString();
      fetchTranscription();
    } else {
      error.value = "No Appointment ID provided";
      isLoading.value = false;
    }
  }

  void fetchTranscription() async {
    isLoading.value = true;
    error.value = "";
    try {
      final dio.Response response = await apiProvider.getTranscription(appointmentId);
      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'];
        if (data['status'] == 'completed' && data['messages'] != null) {
          final List<dynamic> messageList = data['messages'];
          messages.value = messageList.map((m) => {
            'role': m['speaker']?.toString() == 'THERAPIST' ? 'Therapist' : 'Patient',
            'text': m['text']?.toString() ?? '',
            'time': m['startTime'] != null ? _formatTime(m['startTime']) : '',
            'image': m['speaker']?.toString() == 'THERAPIST' 
                ? 'https://ui-avatars.com/api/?name=Therapist&background=0D8ABC&color=fff'
                : 'https://ui-avatars.com/api/?name=Patient&background=random',
          }).toList();
        } else if (data['status'] == 'processing') {
           error.value = "Transcription is currently processing...";
        } else if (data['status'] == 'failed') {
           error.value = "Transcription failed.";
        }
      } else {
         error.value = "Failed to load transcription.";
      }
    } catch (e) {
      if (e is dio.DioException && e.response?.statusCode == 404) {
        error.value = "AI is currently generating your session summary... usually takes 2-3 minutes.";
      } else {
        error.value = 'Transcription not found or error occurred.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  String _formatTime(dynamic seconds) {
    int s = ((seconds is num) ? seconds.toInt() : int.tryParse(seconds.toString())) ?? 0;
    int m = s ~/ 60;
    int remainingS = s % 60;
    return '${m.toString().padLeft(2, '0')}:${remainingS.toString().padLeft(2, '0')}';
  }
}
