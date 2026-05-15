import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../data/network/api_provider.dart';

class DoctorSlotController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final GetStorage box = GetStorage();

  final RxBool isLoading = false.obs;
  
  // Fixtures (weekly schedule)
  final RxList<Map<String, dynamic>> fixtures = <Map<String, dynamic>>[].obs;
  
  // Overrides list (fetched & created locally until refreshed)
  final RxList<Map<String, dynamic>> overrides = <Map<String, dynamic>>[].obs;
  
  // Today's generated slots
  final RxList<Map<String, dynamic>> generatedSlots = <Map<String, dynamic>>[].obs;

  // Schedule config (slotDuration & bufferTime per day)
  // key = day index (0-6), value = {slotDuration, bufferTime}
  final RxMap<int, Map<String, int>> scheduleConfig = <int, Map<String, int>>{}.obs;

  final List<String> dayNames = [
    "SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY",
  ];

  final List<String> dayShort = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];

  @override
  void onInit() {
    super.onInit();
    fetchFixtures();
    // Initialize default schedule config for all days
    for (int i = 0; i < 7; i++) {
      scheduleConfig[i] = {'slotDuration': 30, 'bufferTime': 10};
    }
  }

  Future<void> fetchFixtures() async {
    isLoading.value = true;
    try {
      final response = await apiProvider.getDoctorFixtures();
      if (response.statusCode == 200 && response.data['data'] != null) {
        final List<dynamic> rawData = response.data['data'];

        List<Map<String, dynamic>> mappedFixtures = rawData.map((item) {
          final String dayStr = item['day'] ?? "";
          final int dayIndex = dayNames.indexOf(dayStr.toUpperCase());
          
          final localDuration = box.read('slotDuration_$dayStr');
          final localBuffer = box.read('bufferTime_$dayStr');
          
          final int rawDuration = (item['slotDuration'] ?? localDuration ?? 30) as int;
          final int rawBuffer = (item['bufferTime'] ?? localBuffer ?? 10) as int;
          return {
            "dayOfWeek": dayIndex != -1 ? dayIndex : 0,
            "startTime": item['startTime'] ?? "09:00",
            "endTime": item['endTime'] ?? "17:00",
            "isEnabled": item['isActive'] ?? false,
            // Use user-defined ranges, defaults to at least 1 min duration
            "slotDuration": rawDuration > 0 ? rawDuration : 15,
            "bufferTime": rawBuffer >= 0 ? rawBuffer : 10,
          };
        }).toList();

        // Ensure all 7 days present
        for (int i = 0; i < 7; i++) {
          if (!mappedFixtures.any((f) => f['dayOfWeek'] == i)) {
            mappedFixtures.add({
              "dayOfWeek": i,
              "startTime": "09:00",
              "endTime": "17:00",
              "isEnabled": false,
              "slotDuration": 30,
              "bufferTime": 10,
            });
          }
        }

        mappedFixtures.sort((a, b) => (a['dayOfWeek'] as int).compareTo(b['dayOfWeek'] as int));
        fixtures.value = mappedFixtures;

        // Sync scheduleConfig from fetched data
        for (final f in mappedFixtures) {
          final idx = f['dayOfWeek'] as int;
          scheduleConfig[idx] = {
            'slotDuration': f['slotDuration'] ?? 30,
            'bufferTime': f['bufferTime'] ?? 10,
          };
        }
        scheduleConfig.refresh();
      }
    } catch (e) {
      Get.snackbar("Network Error", "Could not load schedule. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }

  /// Saves a single day fixture to the backend by sending full fixtures list
  void updateDayFixture(int index, Map<String, dynamic> newFixture) {
    fixtures[index] = newFixture;
    fixtures.refresh();
    // Also sync the scheduleConfig
    final dayIdx = newFixture['dayOfWeek'] as int;
    final dayStr = dayNames[dayIdx];
    
    // Persist locally
    box.write('slotDuration_$dayStr', newFixture['slotDuration'] ?? 30);
    box.write('bufferTime_$dayStr', newFixture['bufferTime'] ?? 10);
    
    scheduleConfig[dayIdx] = {
      'slotDuration': newFixture['slotDuration'] ?? 30,
      'bufferTime': newFixture['bufferTime'] ?? 10,
    };
    scheduleConfig.refresh();
    _saveFixtures();
  }

  Future<void> _saveFixtures() async {
    isLoading.value = true;
    try {
      final List<Map<String, dynamic>> apiFormatted = fixtures.map((f) {
        return {
          "day": dayNames[f['dayOfWeek']],
          "startTime": f['startTime'],
          "endTime": f['endTime'],
          "isActive": f['isEnabled'],
          "slotDuration": f['slotDuration'] ?? 30,
          "bufferTime": f['bufferTime'] ?? 10,
        };
      }).toList();

      final response = await apiProvider.updateFixtures(apiFormatted);
      if (response.statusCode == 200) {
        Get.snackbar("Saved", "Schedule updated successfully",
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to save changes. Retrying…");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchGeneratedSlots(String doctorId, String date) async {
    isLoading.value = true;
    try {
      final response = await apiProvider.getSlots(doctorId, date);
      if (response.statusCode == 200 && response.data['data'] != null) {
        generatedSlots.value =
            List<Map<String, dynamic>>.from(response.data['data']);
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch slots.");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addOverride({
    required String date,
    required String type, // FULL_DAY_OFF | PARTIAL_UNAVAILABLE
    List<Map<String, String>>? timeRanges,
  }) async {
    isLoading.value = true;
    try {
      final data = {
        "date": date,
        "type": type,
        "timeRanges": timeRanges ?? [],
      };
      final response = await apiProvider.createOverride(data);
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Add to local list for immediate UI feedback
        overrides.add({
          'date': date,
          'type': type,
          'timeRanges': timeRanges ?? [],
          '_id': response.data['data']?['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        });
        Get.snackbar("Done", "Override added successfully",
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to add override.");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeOverride(String id, int localIndex) async {
    try {
      await apiProvider.deleteOverride(id);
      overrides.removeAt(localIndex);
      Get.snackbar("Removed", "Override deleted",
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar("Error", "Failed to delete override.");
    }
  }

  Future<void> toggleManualBlock({
    required String date,
    required String startTime,
    required String endTime,
    String? doctorId,
  }) async {
    try {
      final data = {"date": date, "startTime": startTime, "endTime": endTime};
      final response = await apiProvider.toggleManualBlock(data);
      if (response.statusCode == 200) {
        if (doctorId != null) fetchGeneratedSlots(doctorId, date);
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to toggle slot.");
    }
  }
}
