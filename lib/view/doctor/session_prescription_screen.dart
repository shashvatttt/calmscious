import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../view_model/prescription_controller.dart';

class SessionPrescriptionScreen extends StatelessWidget {
  final bool isEmbedded;
  const SessionPrescriptionScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PrescriptionController());

    Widget content = Column(
      children: [
        if (!isEmbedded) _buildAppBar(),
        Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xff004d4d)));
                }
                if (controller.error.value.isNotEmpty) {
                  return Center(
                    child: Text(
                      controller.error.value,
                      style: GoogleFonts.inter(color: Colors.redAccent, fontSize: 14),
                    ),
                  );
                }

                bool isDraft = controller.status.value == 'draft';

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildProviderCard(controller),
                      
                      const SizedBox(height: 30),
                      _buildSectionHeader("Session Summary"),
                      const SizedBox(height: 10),
                      isDraft 
                          ? _buildTextField(controller.sessionSummaryController, "Enter session summary...")
                          : _buildMarkdownReadOnlyText(controller.sessionSummary.value),

                      const SizedBox(height: 30),
                      _buildSectionHeader("Focus Area"),
                      const SizedBox(height: 10),
                      isDraft 
                          ? _buildTextField(controller.focusController, "Enter focus area...")
                          : _buildReadOnlyText(controller.focus.value),

                      const SizedBox(height: 30),
                      _buildSectionHeader("Medications", badge: "AI SUGGESTED"),
                      const SizedBox(height: 10),
                      _buildMedicationsList(controller),

                      const SizedBox(height: 30),
                      _buildSectionHeader("Follow Up"),
                      const SizedBox(height: 10),
                      isDraft 
                          ? _buildTextField(controller.followUpController, "Enter follow-up details...")
                          : _buildReadOnlyText(controller.followUp.value),

                      const SizedBox(height: 40),
                      
                      if (isDraft) _buildDraftActions(controller),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                );
              }),
            ),
          ],
        );

    if (isEmbedded) return content;

    return Scaffold(
      backgroundColor: const Color(0xfff8fcfc),
      body: SafeArea(
        child: content,
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xff004d4d)),
            onPressed: () => Get.back(),
          ),
          Text(
            "Session Prescription",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xff004d4d),
            ),
          ),
          const Icon(Icons.more_vert, color: Color(0xff004d4d)),
        ],
      ),
    );
  }

  Widget _buildProviderCard(PrescriptionController controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Obx(() => Image.network(controller.providerImage.value, width: 60, height: 60, fit: BoxFit.cover)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "PROVIDER",
                  style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1),
                ),
                const SizedBox(height: 2),
                Obx(() => Text(
                  controller.providerName.value,
                  style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                )),
                Obx(() => Text(
                  controller.providerTitle.value,
                  style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {String? badge}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
        ),
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xff004d4d),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              badge,
              style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
            ),
          ),
      ],
    );
  }

  Widget _buildTextField(TextEditingController textController, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: TextField(
        controller: textController,
        maxLines: null,
        minLines: 3,
        onChanged: (val) => Get.find<PrescriptionController>().onTextChanged(),
        style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff44474e), height: 1.5),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(color: Colors.grey.shade400),
          contentPadding: const EdgeInsets.all(15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyText(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xfff8fcfc),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.05)),
      ),
      child: Text(
        text.isEmpty ? "No data provided." : text,
        style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff44474e), height: 1.5),
      ),
    );
  }

  Widget _buildMarkdownReadOnlyText(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xfff8fcfc),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.05)),
      ),
      child: text.isEmpty 
          ? Text("No data provided.", style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff44474e))) 
          : MarkdownBody(
              data: text,
              styleSheet: MarkdownStyleSheet(
                p: GoogleFonts.inter(fontSize: 14, color: const Color(0xff44474e), height: 1.5),
                h1: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                listBullet: GoogleFonts.inter(fontSize: 14, color: const Color(0xff44474e)),
              ),
            ),
    );
  }

  Widget _buildMedicationsList(PrescriptionController controller) {
    if (controller.medications.isEmpty) return _buildReadOnlyText("No medications prescribed.");
    return Column(
      children: controller.medications.map((med) {
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xfff1f5f9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.medication_outlined, color: Color(0xff004d4d)),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      med['name'] ?? 'Unknown Medication',
                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff0f172a)),
                    ),
                    if (med['dosage'] != null) ...[
                      const SizedBox(height: 4),
                      Text("Dosage: ${med['dosage']}", style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff475569))),
                    ],
                    if (med['instruction'] != null) ...[
                      const SizedBox(height: 4),
                      Text("Instruction: ${med['instruction']}", style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff475569))),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDraftActions(PrescriptionController controller) {
    return Column(
      children: [
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => controller.restartPrescription(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text("Reject AI Draft", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.red)),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton(
                onPressed: () => isEmbedded ? controller.finalizePrescription() : _showPublishDialog(controller),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: const Color(0xff004d4d),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text("Approve & Send", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showPublishDialog(PrescriptionController controller) {
    Get.defaultDialog(
      title: "Publish Prescription",
      titleStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
      middleText: "Once published, this prescription cannot be edited and the patient will be able to view it. Are you sure?",
      middleTextStyle: GoogleFonts.inter(color: Colors.grey),
      textCancel: "Cancel",
      textConfirm: "Publish",
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xff004d4d),
      onConfirm: () {
        Get.back();
        controller.finalizePrescription();
      },
    );
  }
}
