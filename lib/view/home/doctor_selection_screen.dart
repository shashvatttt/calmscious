import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/doctor_selection_controller.dart';
import '../main/main_screen.dart';

class DoctorSelectionScreen extends StatelessWidget {
  const DoctorSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DoctorSelectionController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Color(0xff004d4d), size: 30),
          onPressed: () => controller.onBack(),
        ),
        title: Text(
          "Choose Doctor",
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text(
              "Available Specialists",
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xff64748b),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xff004d4d)));
                }

                if (controller.error.value.isNotEmpty) {
                  return Center(
                    child: Text(
                      controller.error.value,
                      style: GoogleFonts.inter(color: Colors.red),
                    ),
                  );
                }

                if (controller.doctors.isEmpty) {
                  return Center(
                    child: Text(
                      "No doctors available right now.",
                      style: GoogleFonts.inter(color: const Color(0xff64748b)),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: controller.doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = controller.doctors[index];
                    return _buildDoctorCard(doctor, controller);
                  },
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: MainScreen().customBottomNavigationBar,
    );
  }

  Widget _buildDoctorCard(DoctorModel doctor, DoctorSelectionController controller) {
    return GestureDetector(
      onTap: () => controller.onDoctorSelected(doctor),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Hero(
              tag: 'doctor_${doctor.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  doctor.image ?? '',
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 70,
                    height: 70,
                    color: const Color(0xffd1f5f9),
                    child: const Icon(Icons.person, color: Color(0xff004d4d)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff004d4d),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.specialty,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xff64748b),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Color(0xffffb800), size: 16),
                      const SizedBox(width: 4),
                      Text(
                        "4.9",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xff1a1c1e),
                        ),
                      ),
                      const SizedBox(width: 15),
                      const Icon(Icons.work_history_rounded, color: Color(0xff004d4d), size: 16),
                      const SizedBox(width: 4),
                      Text(
                        "8+ Years",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xff64748b),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xff004d4d).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chevron_right, color: Color(0xff004d4d), size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
