import 'package:calmscious/res/routes/routes_name.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../data/models/slot_model.dart';
import '../data/network/api_provider.dart';
import 'checkout_controller.dart';
import 'patient_appointments_controller.dart';

class DateModel {
  final String day;
  final String date;
  final DateTime dateTime;
  final bool isSelected;

  DateModel({required this.day, required this.date, required this.dateTime, this.isSelected = false});
}

class BookSessionController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  final RxInt selectedDateIndex = 0.obs;
  final RxInt selectedTimeIndex = (-1).obs;
  final RxBool isLoadingSlots = false.obs;
  final RxBool isBooking = false.obs;
  final RxDouble sessionPrice = 500.0.obs;
  
  final RxList<DateModel> dates = <DateModel>[].obs;
  final RxList<SlotModel> availableSlots = <SlotModel>[].obs;
  final RxString errorMessage = ''.obs;

  // Parameters passed to this screen
  final String doctorId = Get.arguments?['doctorId'] ?? "DOC001"; 
  final String doctorName = Get.arguments?['doctorName'] ?? "Doctor";
  final String serviceName = Get.arguments?['serviceName'] ?? "Mindfulness Immersion";

  @override
  void onInit() {
    super.onInit();
    sessionPrice.value = Get.arguments?['doctorFee']?.toDouble() ?? 500.0;
    _generateDates();
    fetchSlots();
  }

  void _generateDates() {
    final now = DateTime.now();
    List<DateModel> generatedDates = [];
    for (int i = 0; i < 7; i++) {
      final date = now.add(Duration(days: i));
      generatedDates.add(DateModel(
        day: DateFormat('EEE').format(date).toUpperCase(),
        date: DateFormat('dd').format(date),
        dateTime: date,
      ));
    }
    dates.value = generatedDates;
  }


  Future<void> fetchSlots() async {
    isLoadingSlots.value = true;
    errorMessage.value = '';
    selectedTimeIndex.value = -1;
    
    try {
      final selectedDate = DateFormat('yyyy-MM-dd').format(dates[selectedDateIndex.value].dateTime);
      final response = await _apiProvider.getSlots(doctorId, selectedDate);
      
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data['data'] ?? [];
        availableSlots.value = data.map((json) => SlotModel.fromJson(json)).toList();
      } else {
        errorMessage.value = response.data['message'] ?? "Failed to fetch slots";
      }
    } catch (e) {
      errorMessage.value = "Error: $e";
    } finally {
      isLoadingSlots.value = false;
    }
  }

  void selectDate(int index) {
    if (selectedDateIndex.value == index) return;
    selectedDateIndex.value = index;
    availableSlots.clear(); // Clear previous slots for better UX
    fetchSlots();
  }

  void selectTime(int index) {
    if (availableSlots[index].isDisabled || availableSlots[index].isBooked) return;
    selectedTimeIndex.value = index;
  }

  String get summaryText {
    if (selectedDateIndex.value >= dates.length) return "";
    final date = dates[selectedDateIndex.value];
    String timeStr = "a time";
    if (selectedTimeIndex.value != -1 && selectedTimeIndex.value < availableSlots.length) {
      timeStr = availableSlots[selectedTimeIndex.value].startTime;
    }
    return "You're booking a $serviceName for ${DateFormat('EEEE, MMM d').format(date.dateTime)} at $timeStr. A link will be sent to your inbox.";
  }

  void onConfirmAppointment() {
    if (selectedTimeIndex.value == -1) {
      Get.snackbar("Error", "Please select a time slot", snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final selectedSlot = availableSlots[selectedTimeIndex.value];
    final selectedDate = DateFormat('yyyy-MM-dd').format(dates[selectedDateIndex.value].dateTime);

    final Map<String, dynamic> appointmentData = {
      'title': serviceName,
      'type': 'Consultation',
      'coach': doctorName,
      'duration': '45-60 Mins', // Standard duration
      'image': 'https://images.unsplash.com/photo-1559757175-5700dde675bc?q=80&w=400',
      'date': selectedDate,
      'time': selectedSlot.startTime,
      'doctorId': doctorId,
    };

    final checkoutController = Get.find<CheckoutController>();
    checkoutController.setCheckoutData(appointmentData, sessionPrice.value);
    
    Get.toNamed(RouteName.reviewSummaryScreen);
  }

  Future<void> processFinalBooking() async {
    isBooking.value = true;
    try {
      final selectedDate = DateFormat('yyyy-MM-dd').format(dates[selectedDateIndex.value].dateTime);
      final selectedSlot = availableSlots[selectedTimeIndex.value];

      final payload = {
        "doctorId": doctorId,
        "date": selectedDate,
        "slotId": selectedSlot.startTime,
        "serviceName": serviceName,
        "meetingType": "GOOGLE_MEET"
      };

      final response = await _apiProvider.createAppointment(payload);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final appointmentId = response.data['data']['_id'];
        await _confirmSimulatedPayment(appointmentId);
      } else {
        Get.snackbar("Booking Failed", response.data['message'] ?? "Unknown error");
      }
    } catch (e) {
      Get.snackbar("Error", "Booking error: $e");
    } finally {
      isBooking.value = false;
    }
  }

  Future<void> _confirmSimulatedPayment(String appointmentId) async {
    // Mocking razorpay response
    final mockRazorpayData = {
      "razorpay_order_id": "order_mock_${DateTime.now().millisecondsSinceEpoch}",
      "razorpay_payment_id": "pay_mock_${DateTime.now().millisecondsSinceEpoch}",
      "razorpay_signature": "sig_mock"
    };

    try {
      final confirmRes = await _apiProvider.confirmAppointment(appointmentId, mockRazorpayData);
      if (confirmRes.statusCode == 200) {
        Get.snackbar(
          "Appointment Confirmed!",
          "A booking link has been sent to your primary email address.",
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xff004d4d),
          colorText: Colors.white,
        );
        // Navigate to real appointments screen
        Get.offNamed(RouteName.patientAppointmentsScreen);
        if (Get.isRegistered<PatientAppointmentsController>()) {
          Get.find<PatientAppointmentsController>().fetchAppointments();
        }
      } else {
        Get.snackbar("Confirmation Failed", confirmRes.data['message'] ?? "Unknown error");
      }
    } catch (e) {
      Get.snackbar("Error", "Confirmation error: $e");
    }
  }

  void onBack() {
    Get.back();
  }
}
