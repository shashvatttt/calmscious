import 'package:get/get.dart';
import 'checkout_controller.dart';
import '../../res/routes/routes_name.dart';
import 'book_session_controller.dart';

class CheckoutController extends GetxController {
  final RxString selectedPaymentMethod = "Google Pay UPI".obs;
  final RxDouble grandTotal = 1099.0.obs;

  final RxMap<String, dynamic> itemInfo = <String, dynamic>{
    'title': 'State of mind',
    'type': 'Course',
    'coach': 'Jhanvi',
    'duration': '24 Hours',
    'image': 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=400',
  }.obs;

  void setCheckoutData(Map<String, dynamic> data, double total) {
    itemInfo.value = data;
    grandTotal.value = total;
  }

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  void continueToSummary() {
    Get.toNamed(RouteName.reviewSummaryScreen);
  }

  void completePayment() {
    if (itemInfo['type'] == 'Consultation') {
      final bookController = Get.find<BookSessionController>();
      bookController.processFinalBooking();
    } else {
      // Default course/book payment success
      Get.toNamed(RouteName.paymentSuccessScreen);
    }
  }

  void viewReceipt() {
    Get.toNamed(RouteName.eReceiptScreen);
  }

  void backToHome() {
    Get.offAllNamed(RouteName.homeScreen);
  }
}
