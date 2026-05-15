import 'package:get/get.dart';
import '../data/models/journal_model.dart';
import '../data/network/api_provider.dart';

class JournalController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  final RxList<JournalModel> journals = <JournalModel>[].obs;
  final Rx<JournalStreak?> streak = Rx<JournalStreak?>(null);
  final RxBool isLoading = false.obs;
  
  final RxInt selectedMoodTrend = 0.obs; // For the chart

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    await Future.wait([
      fetchJournals(),
      fetchStreak(),
    ]);
    isLoading.value = false;
  }

  Future<void> fetchJournals() async {
    try {
      final response = await _apiProvider.getJournals();
      if (response.statusCode == 200) {
        final List data = response.data;
        journals.assignAll(data.map((e) => JournalModel.fromJson(e)).toList());
      }
    } catch (e) {
      print('Error fetching journals: $e');
    }
  }

  Future<void> fetchStreak() async {
    try {
      final response = await _apiProvider.getJournalStreak();
      if (response.statusCode == 200) {
        streak.value = JournalStreak.fromJson(response.data);
      }
    } catch (e) {
      print('Error fetching streak: $e');
    }
  }

  Future<bool> addJournal(String content, int mood, String privacy) async {
    try {
      isLoading.value = true;
      final response = await _apiProvider.createJournal({
        'content': content,
        'mood': mood,
        'privacy': privacy,
      });
      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to save journal: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Helper for charts: Map mood to a value for fl_chart
  List<double> get moodTrendData {
    if (journals.isEmpty) return [];
    // Take last 7 entries for the trend
    return journals.reversed.take(7).map((e) => e.mood.toDouble()).toList();
  }
}
