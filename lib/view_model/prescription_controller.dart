import 'dart:async';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/network/api_provider.dart';

class PrescriptionController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  late String appointmentId;
  
  final RxBool isLoading = true.obs;
  final RxBool isSyncing = false.obs;
  final RxString error = "".obs;
  Timer? _debounceTimer;
  
  final RxString status = "".obs;

  final RxString providerName = "Calmscious Professional".obs;
  final RxString providerTitle = "Provider".obs;
  final RxString providerImage = "https://ui-avatars.com/api/?name=Calmscious&background=0D8ABC&color=fff".obs;

  // Controllers for draft edit mode
  final TextEditingController sessionSummaryController = TextEditingController();
  final TextEditingController focusController = TextEditingController();
  final TextEditingController dailyExercisesController = TextEditingController();
  final TextEditingController weeklyPracticeController = TextEditingController();
  final TextEditingController lifestyleGuidanceController = TextEditingController();
  final TextEditingController followUpController = TextEditingController();

  // Observable strings for finalized mode
  final RxString sessionSummary = "".obs;
  final RxString focus = "".obs;
  final RxString followUp = "".obs;
  final RxList<Map<String, dynamic>> medications = <Map<String, dynamic>>[].obs;
  final RxList<String> dailyExercises = <String>[].obs;
  final RxList<String> weeklyPractice = <String>[].obs;
  final RxList<String> lifestyleGuidance = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      appointmentId = Get.arguments.toString();
      fetchPrescription();
    } else {
      error.value = "No Appointment ID provided";
      isLoading.value = false;
    }
  }

  void fetchPrescription() async {
    isLoading.value = true;
    error.value = "";
    try {
      final dio.Response response = await apiProvider.getPrescription(appointmentId);
      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'];
        status.value = data['status']?.toString() ?? 'draft';
        providerName.value = data['provider']?.toString() ?? providerName.value;
        
        sessionSummary.value = data['sessionSummary']?.toString() ?? '';
        focus.value = data['focus']?.toString() ?? '';
        followUp.value = data['followUp']?.toString() ?? '';
        
        final medsRaw = data['medications'];
        if (medsRaw is List) {
          medications.value = medsRaw.map((e) => Map<String, dynamic>.from(e)).toList();
        } else {
          medications.clear();
        }
        
        dailyExercises.value = _parseStringList(data['dailyExercises']);
        weeklyPractice.value = _parseStringList(data['weeklyPractice']);
        lifestyleGuidance.value = _parseStringList(data['lifestyleGuidance']);
        
        // Sync to edit controllers
        sessionSummaryController.text = sessionSummary.value;
        focusController.text = focus.value;
        followUpController.text = followUp.value;
        dailyExercisesController.text = dailyExercises.join('\n');
        weeklyPracticeController.text = weeklyPractice.join('\n');
        lifestyleGuidanceController.text = lifestyleGuidance.join('\n');
        
      } else {
         error.value = "Failed to load prescription.";
      }
    } catch (e) {
      error.value = 'Prescription not found or error occurred.';
    } finally {
      isLoading.value = false;
    }
  }

  void onTextChanged() {
    isSyncing.value = true;
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 1500), () {
      saveDraft(silent: true);
    });
  }

  List<String> _parseStringList(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    return [];
  }

  void saveDraft({bool silent = false}) async {
    isSyncing.value = true;
    try {
      final data = {
        "sessionSummary": sessionSummaryController.text,
        "focus": focusController.text,
        "provider": providerName.value,
        "dailyExercises": dailyExercisesController.text.split('\n').where((e) => e.trim().isNotEmpty).toList(),
        "weeklyPractice": weeklyPracticeController.text.split('\n').where((e) => e.trim().isNotEmpty).toList(),
        "lifestyleGuidance": lifestyleGuidanceController.text.split('\n').where((e) => e.trim().isNotEmpty).toList(),
        "followUp": followUpController.text,
      };
      
      final res = await apiProvider.updatePrescription(appointmentId, data);
      if (res.statusCode == 200) {
        if (!silent) Get.snackbar("Success", "Draft saved successfully.");
        // We do not re-fetch prescription on silent save as it forces a loading UI flicker and wipes cursor focus.
      }
    } catch (e) {
      if (!silent) Get.snackbar("Error", "Failed to save draft.");
    } finally {
      isSyncing.value = false;
    }
  }

  void finalizePrescription() async {
    try {
      // Auto-save before finalizing
      await apiProvider.updatePrescription(appointmentId, {
        "sessionSummary": sessionSummaryController.text,
        "focus": focusController.text,
        "provider": providerName.value,
        "dailyExercises": dailyExercisesController.text.split('\n').where((e) => e.trim().isNotEmpty).toList(),
        "weeklyPractice": weeklyPracticeController.text.split('\n').where((e) => e.trim().isNotEmpty).toList(),
        "lifestyleGuidance": lifestyleGuidanceController.text.split('\n').where((e) => e.trim().isNotEmpty).toList(),
        "followUp": followUpController.text,
      });

      final res = await apiProvider.finalizePrescription(appointmentId);
      if (res.statusCode == 200) {
        Get.snackbar("Published", "Prescription has been finalized.");
        Get.back(); // Navigate back to Dashboard (or the spec requirement)
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to finalize prescription.");
    }
  }

  void restartPrescription() async {
    try {
      isLoading.value = true;
      final res = await apiProvider.restartPrescription(appointmentId);
      if (res.statusCode == 200) {
        Get.snackbar("Restarted", "AI is regenerating the prescription format.");
        fetchPrescription();
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to restart prescription process.");
      isLoading.value = false;
    }
  }

  void onBack() {
    Get.back();
  }

  void onReschedule() {
    Get.snackbar("Notice", "Rescheduling feature coming soon.");
  }
}
