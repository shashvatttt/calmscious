import 'dart:io';
import 'package:flutter/material.dart';
import 'package:calmscious/data/models/appointment_model.dart';
import 'package:calmscious/data/network/api_provider.dart';
import 'package:get/get.dart' hide Response;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

class OrderHistoryController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  final RxBool isLoading = true.obs;
  final RxList<AppointmentModel> orders = <AppointmentModel>[].obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await _apiProvider.getPatientAppointments();
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data['data'] ?? [];
        orders.value = data.map((json) => AppointmentModel.fromJson(json)).toList();
        // Sort by date descending
        orders.sort((a, b) => b.startTime.compareTo(a.startTime));
      } else {
        errorMessage.value = response.data['message'] ?? 'Failed to fetch history';
      }
    } catch (e) {
      errorMessage.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void onBack() {
    Get.back();
  }

  Future<void> downloadReceipt(String appointmentId) async {
    try {
      final response = await _apiProvider.getAppointmentReceipt(appointmentId);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List<int>) {
          // Check for "not generated yet" error message
          if (data.length < 500) {
            final text = String.fromCharCodes(data);
            if (text.toLowerCase().contains("not generated")) {
              Get.snackbar(
                "Info",
                "Receipt not generated yet. Please try again in a few minutes.",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xff004d4d),
                colorText: Colors.white,
              );
              return;
            }
          }

          final directory = await getTemporaryDirectory();
          final filePath = '${directory.path}/receipt_$appointmentId.pdf';
          final file = File(filePath);
          await file.writeAsBytes(data);

          await OpenFilex.open(filePath);
        } else {
          Get.snackbar("Error", "Invalid receipt data received");
        }
      } else {
        Get.snackbar("Error", "Failed to fetch receipt");
      }
    } catch (e) {
      Get.snackbar("Error", "Error downloading receipt: $e");
    }
  }
}
