import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import '../data/network/api_provider.dart';
import 'cart_controller.dart';
import '../../res/routes/routes_name.dart';
class PurchaseController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final CartController cartController = Get.find<CartController>();

  final RxBool isProcessing = false.obs;

  Future<void> checkoutBooks() async {
    isProcessing.value = true;
    try {
      // For each book in cart, initiate purchase
      // Note: In a real app, you might want a batch purchase API, 
      // but spec says POST /api/books/:id/purchase
      
      for (var item in cartController.cartItems) {
        if (item.bookId != null) {
          final data = {
            "type": item.type,
            "deliveryAddress": item.type == 'HARDCOPY' ? {
              "name": "User Name", // Should come from ProfileController
              "mobile": "9999999999",
              "addressLine": "Default Address",
              "city": "Delhi",
              "state": "Delhi",
              "pincode": "110001"
            } : null
          };

          final dio.Response response = await apiProvider.initBookPurchase(item.bookId!, data);
          
          if (response.statusCode == 200) {
            final purchaseId = response.data['data']['_id'];
            // Proceed to payment verification (Razorpay logic would go here)
            // For now, we simulate success
            await verifyPayment(purchaseId, {
              "razorpay_order_id": "mock_order_id",
              "razorpay_payment_id": "mock_payment_id",
              "razorpay_signature": "mock_signature"
            });
          }
        }
      }
      
      cartController.cartItems.clear();
      Get.offAllNamed(RouteName.paymentSuccessScreen);
      Get.snackbar("Success", "Purchase completed successfully. Check 'My Books' library.");
      
    } catch (e) {
      Get.snackbar("Error", "Checkout failed: ${e.toString()}");
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> verifyPayment(String purchaseId, Map<String, dynamic> razorpayData) async {
    try {
      final dio.Response response = await apiProvider.verifyBookPayment({
        "purchaseId": purchaseId,
        "razorpayData": razorpayData
      });
      
      if (response.statusCode == 200) {
        // Success
      }
    } catch (e) {
      Get.log("Payment verification failed for $purchaseId");
    }
  }
}
