import 'package:calmscious/data/network/api_provider.dart';
import 'package:get/get.dart';

class ClientDetailsController extends GetxController {
  final RxString searchQuery = ''.obs;

  final RxList<Map<String, dynamic>> clients = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _allClients = <Map<String, dynamic>>[].obs;

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchClients();
  }

  Future<void> fetchClients() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final apiProvider = Get.find<ApiProvider>();
      final response = await apiProvider.getDoctorAppointments();
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        final Map<String, Map<String, dynamic>> uniqueClients = {};

        for (var item in data) {
          final apt = item as Map<String, dynamic>;
          
          String userId = '';
          String name = apt['patientName'] ?? 'Counselling Session';
          Map<String, dynamic>? userMap;
          
          if (apt['userId'] is Map) {
            userMap = apt['userId'] as Map<String, dynamic>;
            userId = userMap['_id'] ?? '';
            name = userMap['name'] ?? name;
          } else if (apt['userId'] is String) {
            userId = apt['userId'];
          }

          if (userId.isNotEmpty && !uniqueClients.containsKey(userId)) {
            uniqueClients[userId] = {
              'id': userId,
              'name': name,
              'age': 'N/A', 
              'focus': apt['problemDescription'] ?? apt['serviceName'] ?? 'Session',
              'progress': 0.65, 
              'image': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=200',
              'lastAppointment': apt['startTime'],
            };
          }
        }
        _allClients.value = uniqueClients.values.toList();
        clients.value = List.from(_allClients);
      } else {
         errorMessage.value = 'Failed to load clients';
      }
    } catch (e) {
      errorMessage.value = 'Failed: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      clients.value = List.from(_allClients);
    } else {
      clients.value = _allClients.where((c) {
        return c['name'].toString().toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
  }
}
