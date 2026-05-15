import 'package:get/get.dart';
import '../data/models/ecommerce_models.dart';
import '../data/network/api_provider.dart';

class ShopReceiptController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final Rx<EReceipt?> receipt = Rx<EReceipt?>(null);
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Expects the MongoDB _id of the order passed as Get.arguments
    final String? orderId = Get.arguments as String?;
    if (orderId != null && orderId.isNotEmpty) {
      fetchReceipt(orderId);
    } else {
      error.value = 'No order ID provided.';
      isLoading.value = false;
    }
  }

  Future<void> fetchReceipt(String orderId) async {
    try {
      isLoading.value = true;
      error.value = '';
      final response = await apiProvider.getOrderReceipt(orderId);
      if (response.statusCode == 200 && response.data['success'] == true) {
        receipt.value = EReceipt.fromJson(response.data['data']);
      } else {
        error.value = response.data['message'] ?? 'Could not fetch receipt.';
      }
    } catch (e) {
      error.value = 'Failed to load receipt. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}
