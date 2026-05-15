import 'package:get/get.dart';
import '../../data/network/api_provider.dart';

class DoctorAccountController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final RxBool isLoading = false.obs;
  final RxString upiId = "".obs;
  final RxString accountNumber = "".obs;
  final RxString ifsc = "".obs;
  final RxString accountHolderName = "".obs;
  final RxBool isVerified = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAccountDetails();
  }

  Future<void> fetchAccountDetails() async {
    isLoading.value = true;
    try {
      final response = await apiProvider.getAccount();
      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'];
        upiId.value = data['upiId'] ?? "";
        accountNumber.value = data['accountNumber'] ?? ""; // This is usually masked/encrypted in response
        ifsc.value = data['ifsc'] ?? "";
        accountHolderName.value = data['accountHolderName'] ?? "";
        isVerified.value = data['isVerified'] ?? false;
      }
    } catch (e) {
      print("Error fetching account details: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveAccountDetails({
    required String upi,
    required String accNum,
    required String ifscCode,
    required String holderName,
  }) async {
    isLoading.value = true;
    try {
      final data = {
        "upiId": upi,
        "accountNumber": accNum,
        "ifsc": ifscCode,
        "accountHolderName": holderName,
      };
      
      final response = await apiProvider.saveAccount(data);
      if (response.statusCode == 200) {
        Get.snackbar("Success", "Account details saved successfully");
        fetchAccountDetails();
      } else {
        Get.snackbar("Error", response.data['message'] ?? "Failed to save details");
      }
    } catch (e) {
      Get.snackbar("Error", "An unexpected error occurred");
    } finally {
      isLoading.value = false;
    }
  }
}
