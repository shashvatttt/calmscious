import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../res/routes/routes_name.dart';
import '../../view_model/session_details_controller.dart';
import 'session_prescription_screen.dart';
import 'session_transcription_screen.dart';

class SessionDetailsScreen extends StatelessWidget {
  const SessionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SessionDetailsController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fcfc),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: Obx(() {
                // Remove the special tabbed state for finished sessions as we now use dedicated buttons
                // to navigate to the full transcription/prescription screens.


                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      if (controller.isProcessingAI.value) _buildJoinBanner(controller),
                      if (!controller.isProcessingAI.value) ...[
                        _buildClientInfoCard(controller),
                        const SizedBox(height: 20),
                        _buildJoinBanner(controller),
                        
                        // Action Buttons for Finished Sessions
                        if (controller.status.value == "COMPLETED" || controller.status.value == "REVIEW" || controller.status.value == "FINALIZED") ...[
                          const SizedBox(height: 10),
                          _buildActionButtons(controller),
                        ],

                        const SizedBox(height: 40),
                        _buildRecentVisitsHeader(),
                        const SizedBox(height: 20),
                        _buildVisitsList(controller),
                        const SizedBox(height: 40),
                        _buildQuote(),
                        const SizedBox(height: 40),
                      ],
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xff44474e)),
            onPressed: () => Get.back(),
          ),
          Text(
            "Session Details",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xff004d4d),
            ),
          ),
          const Icon(Icons.more_vert, color: Color(0xff44474e)),
        ],
      ),
    );
  }

  Widget _buildClientInfoCard(SessionDetailsController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ACTIVE CLIENT",
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      controller.clientName.value,
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xff004d4d),
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(controller.clientImage.value, width: 70, height: 70, fit: BoxFit.cover),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
              const SizedBox(width: 5),
              Text(
                controller.focusArea.value,
                style: GoogleFonts.inter(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              _buildMetricItem("DURATION", controller.duration.value),
              const SizedBox(width: 15),
              _buildMetricItem("FOCUS AREA", controller.specificFocus.value),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xfff8fcfc),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(SessionDetailsController controller) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => Get.toNamed(RouteName.sessionPrescriptionScreen, arguments: controller.appointmentId.value),
            child: _buildActionButton(
              label: "SEE PRESCRIPTION",
              icon: Icons.assignment_outlined,
              color: const Color(0xff004d4d),
              textColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: GestureDetector(
            onTap: () => Get.toNamed(RouteName.sessionTranscriptionScreen, arguments: controller.appointmentId.value),
            child: _buildActionButton(
              label: "SEE TRANSCRIPTION",
              icon: Icons.record_voice_over_outlined,
              color: const Color(0xffd7f3f5),
              textColor: const Color(0xff004d4d),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildJoinBanner(SessionDetailsController controller) {
    return Obx(() {
      if (controller.isProcessingAI.value) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xfff5f3ff),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: const Color(0xff8b5cf6).withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 25, height: 25, 
                child: CircularProgressIndicator(color: Color(0xff8b5cf6), strokeWidth: 3),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "AI Generating Summary",
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xff5b21b6)),
                    ),
                    Text(
                      "usually takes 2-3 minutes...",
                      style: GoogleFonts.inter(fontSize: 12, color: const Color(0xff6d28d9)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      if (controller.meetLink.value.isEmpty || controller.status.value == "COMPLETED") return const SizedBox.shrink();
      
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xff39d2d2),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: const Color(0xff39d2d2).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.video_call, color: Colors.white, size: 28),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Session is Ready",
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        "Join the Google Meet now",
                        style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withOpacity(0.9)),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final url = Uri.parse(controller.meetLink.value);
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                      // Set up a background listener trick or rely on lifecycle
                      // App lifecycle resumes can be captured via WidgetsBinding
                    } else {
                      Get.snackbar("Error", "Could not launch link");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xff39d2d2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    elevation: 0,
                  ),
                  child: Text(
                    "JOIN",
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: textColor, size: 32),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: textColor, letterSpacing: 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentVisitsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Recent Sanctuary Visits",
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xffd7f3f5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            "4 SESSIONS",
            style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
          ),
        ),
      ],
    );
  }

  Widget _buildVisitsList(SessionDetailsController controller) {
    return Column(
      children: controller.recentVisits.map((visit) => _buildVisitItem(visit)).toList(),
    );
  }

  Widget _buildVisitItem(Map<String, dynamic> visit) {
    IconData getIcon(String iconName) {
      switch (iconName) {
        case 'calendar_today_outlined': return Icons.calendar_today_outlined;
        case 'spa_outlined': return Icons.spa_outlined;
        case 'eco_outlined': return Icons.eco_outlined;
        default: return Icons.event;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xffd7f3f5).withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(getIcon(visit['icon']), color: const Color(0xff004d4d), size: 22),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visit['title'],
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                ),
                const SizedBox(height: 4),
                Text(
                  "${visit['date']} • ${visit['time']}",
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildQuote() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          children: [
            Container(width: 40, height: 2, color: const Color(0xff91dce0).withOpacity(0.5)),
            const SizedBox(height: 20),
            Text(
              "\"Healing is not a linear journey, but a garden that requires daily tending.\"",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Colors.grey.withOpacity(0.6),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.calendar_today_rounded, "SCHEDULE", false),
          _buildNavItem(Icons.people_rounded, "CLIENTS", true),
          _buildNavItem(Icons.book_outlined, "JOURNAL", false),
          _buildNavItem(Icons.person_outline_rounded, "PROFILE", false),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isSelected) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isSelected) 
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xffd7f3f5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xff004d4d), size: 24),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                ),
              ],
            ),
          )
        else ...[
          Icon(icon, color: Colors.grey, size: 26),
          const SizedBox(height: 5),
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ]
      ],
    );
  }
}
