import 'dart:io';
import 'package:flutter/material.dart';
import 'package:calmscious/data/network/api_provider.dart';
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart' hide Response;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import '../../data/models/appointment_model.dart';

class PatientAppointmentsController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  final RxBool isLoading = true.obs;
  final RxList<AppointmentModel> upcomingAppointments = <AppointmentModel>[].obs;
  final RxList<AppointmentModel> pastAppointments = <AppointmentModel>[].obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAppointments();
  }

  Future<void> fetchAppointments() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await _apiProvider.getPatientAppointments();
      if (response.statusCode == 200 && response.data != null) {
        final dynamic responseData = response.data['data'];
        final List<dynamic> data = (responseData is Map && responseData.containsKey('data'))
            ? responseData['data'] as List<dynamic>
            : (responseData is List ? responseData as List<dynamic> : []);
        List<AppointmentModel> appointments = data.map((json) => AppointmentModel.fromJson(json)).toList();
        
        final now = DateTime.now();
        final upcomingList = appointments.where((a) {
          final startTimeStr = a.startTime.endsWith('Z') ? a.startTime.substring(0, a.startTime.length - 1) : a.startTime;
          final startTime = DateTime.tryParse(startTimeStr);
          return startTime != null && startTime.isAfter(now) && 
                 a.status != 'CANCELLED' && a.status != 'COMPLETED' && a.status != 'FINALIZED';
        }).toList();
        
        upcomingList.sort((a, b) {
          final timeA = DateTime.tryParse(a.startTime.endsWith('Z') ? a.startTime.substring(0, a.startTime.length - 1) : a.startTime) ?? DateTime.now();
          final timeB = DateTime.tryParse(b.startTime.endsWith('Z') ? b.startTime.substring(0, b.startTime.length - 1) : b.startTime) ?? DateTime.now();
          return timeA.compareTo(timeB); // Ascending: earliest first
        });
        
        final pastList = appointments.where((a) {
          final startTimeStr = a.startTime.endsWith('Z') ? a.startTime.substring(0, a.startTime.length - 1) : a.startTime;
          final startTime = DateTime.tryParse(startTimeStr);
          return startTime != null && (startTime.isBefore(now) || 
                 a.status == 'CANCELLED' || a.status == 'COMPLETED' || a.status == 'FINALIZED');
        }).toList();

        pastList.sort((a, b) {
          final timeA = DateTime.tryParse(a.startTime.endsWith('Z') ? a.startTime.substring(0, a.startTime.length - 1) : a.startTime) ?? DateTime.now();
          final timeB = DateTime.tryParse(b.startTime.endsWith('Z') ? b.startTime.substring(0, b.startTime.length - 1) : b.startTime) ?? DateTime.now();
          return timeB.compareTo(timeA); // Descending: most recent first
        });

        upcomingAppointments.value = upcomingList;
        pastAppointments.value = pastList;
        
      } else {
        errorMessage.value = response.data['message'] ?? 'Failed to fetch appointments';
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
          // Check if it's the "not generated" message disguised as bytes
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
