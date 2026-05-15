import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../res/routes/routes_name.dart';
import '../../view_model/doctor_dashboard_controller.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DoctorDashboardController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fcfc),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildHeader(controller),
              const SizedBox(height: 30),
              _buildStatsCards(controller),
              const SizedBox(height: 30),
              _buildEngagementTrends(controller),
              const SizedBox(height: 30),
              _buildUpcomingSessions(controller),
              const SizedBox(height: 30),
              _buildRecentSessions(controller),
              const SizedBox(height: 100), // Bottom spacing for navigation
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader(DoctorDashboardController controller) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Get.toNamed(RouteName.coachProfileScreen),
          child: const CircleAvatar(
            radius: 25,
            backgroundImage: NetworkImage(
              'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=1888&auto=format&fit=crop',
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "GOOD AFTERNOON",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                  letterSpacing: 1.2,
                ),
              ),
              Obx(
                () => Text(
                  "${controller.userName.value}!",
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff1a1c1e),
                  ),
                ),
              ),
            ],
          ),
        ),
        Stack(
          children: [
            const Icon(
              Icons.notifications_none_outlined,
              size: 30,
              color: Color(0xff004d4d),
            ),
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsCards(DoctorDashboardController controller) {
    return Obx(
      () => Column(
        children: [
          GestureDetector(
            onTap: () => Get.toNamed(RouteName.clientDetailsScreen),
            child: _buildStatsCard(
              title: "TOTAL CLIENTS",
              value: controller.totalClients.value.toString(),
              subtitle: "+12% from last month",
              color: Colors.white,
              textColor: const Color(0xff004d4d),
            ),
          ),
          const SizedBox(height: 15),
          GestureDetector(
            onTap: () => Get.toNamed(RouteName.coachDetailsScreen),
            child: _buildStatsCard(
              title: "TOTAL COACHES",
              value: "456", // Keep mock for now or fetch if API exists
              showAvatars: true,
              color: const Color(0xffd7f3f5).withOpacity(0.8),
              textColor: const Color(0xff004d4d),
            ),
          ),
          const SizedBox(height: 15),
          _buildStatsCard(
            title: "TOTAL SESSIONS",
            value: controller.totalSessionsCount.value.toString(),
            showProgressBar: true,
            color: const Color(0xff004d4d),
            textColor: Colors.white,
          ),
          const SizedBox(height: 15),
          GestureDetector(
            onTap: () => Get.toNamed(RouteName.doctorSlotScreen),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: const Color(0xff39d2d2),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "AVAILABILITY",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.8),
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "MANAGE SLOTS",
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.calendar_month, color: Colors.white, size: 40),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          GestureDetector(
            onTap: () => Get.toNamed(RouteName.doctorSessionsScreen),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xff1a1c1e),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "SESSION HISTORY",
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.5),
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          "REVIEW & FINALIZE",
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Approve AI prescriptions for patients",
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.history_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard({
    required String title,
    required String value,
    String? subtitle,
    bool showAvatars = false,
    bool showProgressBar = false,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textColor.withOpacity(0.6),
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  size: 16,
                  color: textColor.withOpacity(0.7),
                ),
                const SizedBox(width: 5),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: textColor.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ],
          if (showAvatars) ...[
            const SizedBox(height: 15),
            Row(
              children:
                  List.generate(4, (index) {
                    return Align(
                      widthFactor: 0.8,
                      child: CircleAvatarWithBorder(
                        radius: 15,
                        borderWidth: 2,
                        borderColor: Colors.white,
                        backgroundImage: NetworkImage(
                          'https://i.pravatar.cc/100?img=${index + 10}',
                        ),
                      ),
                    );
                  })..add(
                    Align(
                      widthFactor: 0.8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xff004d4d),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Text(
                          "+22",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
            ),
          ],
          if (showProgressBar) ...[
            const SizedBox(height: 20),
            Container(
              height: 8,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.7,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xff91dce0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEngagementTrends(DoctorDashboardController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "User Engagement Trends",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xff1a1c1e),
            ),
          ),
          const SizedBox(height: 20),
          _buildTrendTabs(controller),
          const SizedBox(height: 40),
          _buildBarChart(controller),
        ],
      ),
    );
  }

  Widget _buildTrendTabs(DoctorDashboardController controller) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xfff8fcfc),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Obx(
        () => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTabItem(
              "WEEKS",
              controller.selectedTrendTab.value == "WEEKS",
              () => controller.setTrendTab("WEEKS"),
            ),
            _buildTabItem(
              "MONTHS",
              controller.selectedTrendTab.value == "MONTHS",
              () => controller.setTrendTab("MONTHS"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(String text, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xff004d4d) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildBarChart(DoctorDashboardController controller) {
    final months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL"];
    return Obx(() {
      final data = controller.selectedTrendTab.value == "MONTHS"
          ? controller.monthlyData
          : controller.weeklyData;

      return SizedBox(
        height: 200,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(months.length, (index) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 35,
                  height: data[index] * 1.5,
                  decoration: BoxDecoration(
                    color: index == 2 || index == 5
                        ? const Color(0xff004d4d)
                        : const Color(0xffd7f3f5),
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  months[index],
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ],
            );
          }),
        ),
      );
    });
  }

  Widget _buildUpcomingSessions(DoctorDashboardController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xff004d4d)),
        );
      }
      if (controller.errorMessage.value.isNotEmpty) {
        return Center(
          child: Text(
            controller.errorMessage.value,
            style: const TextStyle(color: Colors.red),
          ),
        );
      }
      if (controller.upcomingSessions.isEmpty) {
        return const Center(
          child: Text(
            "No upcoming sessions",
            style: TextStyle(color: Colors.grey),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBotReminder(),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Upcoming Sessions",
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff004d4d),
                ),
              ),
              const Icon(Icons.more_horiz, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 15),
          ...controller.upcomingSessions.map(
            (session) => _buildSessionItem(session),
          ),
        ],
      );
    });
  }

  Widget _buildSessionItem(Map<String, dynamic> session) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xfff8fcfc),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              session['image'] ?? '',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session['title'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${session['date']} at ${session['time']}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final meetLink = session['meetLink'];
              if (meetLink != null && meetLink.toString().isNotEmpty) {
                final url = Uri.parse(meetLink.toString());
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } else {
                  Get.snackbar("Error", "Could not launch meeting link");
                }
              } else {
                Get.toNamed(
                  RouteName.clientDetailsScreen,
                  arguments: session['id'],
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: session['meetLink'] != null
                  ? const Color(0xff39d2d2)
                  : Colors.white,
              foregroundColor: session['meetLink'] != null
                  ? Colors.white
                  : const Color(0xff39d2d2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              elevation: 0,
            ),
            child: Text(
              session['meetLink'] != null ? "JOIN" : "DETAILS",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
          if (session['meetLink'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: GestureDetector(
                onTap: () => Get.toNamed(
                  RouteName.clientDetailsScreen,
                  arguments: session['id'],
                ),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    color: Color(0xff004d4d),
                    size: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentSessions(DoctorDashboardController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xff004d4d)),
        );
      }
      if (controller.recentSessions.isEmpty) {
        return const SizedBox.shrink(); // Hide if no history
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Recent Sessions",
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff004d4d),
                ),
              ),
              GestureDetector(
                onTap: () => Get.toNamed(RouteName.doctorSessionsScreen),
                child: Text(
                  "VIEW ALL",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...controller.recentSessions.map(
            (session) => _buildRecentSessionItem(session),
          ),
        ],
      );
    });
  }

  Widget _buildRecentSessionItem(Map<String, dynamic> session) {
    return GestureDetector(
      onTap: () {
        Get.toNamed(RouteName.sessionDetailsScreen, arguments: session['id']);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xffd7f3f5).withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: Color(0xff004d4d),
                size: 24,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session['title'],
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff004d4d),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (session['isWaitingOnAI'] == true) ...[
                        const SizedBox(
                          width: 12, height: 12,
                          child: CircularProgressIndicator(color: Color(0xff8b5cf6), strokeWidth: 2),
                        ),
                        const SizedBox(width: 5),
                        Text("Waiting for AI", style: GoogleFonts.inter(fontSize: 12, color: const Color(0xff8b5cf6), fontWeight: FontWeight.bold)),
                      ] else if (session['needsAction'] == true) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                          child: Text("ACTION REQUIRED", style: GoogleFonts.inter(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold)),
                        ),
                      ] else ...[
                        Text(
                          session['status'],
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: (session['isFinalized'] == true) ? Colors.green : Colors.grey,
                            fontWeight: (session['isFinalized'] == true) ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (session['status'] != 'SOON' && session['status'] != 'UPCOMING') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildDashboardActionButton(
                          "PRESCRIPTION",
                          Icons.assignment_outlined,
                          (session['needsAction'] == true) ? Colors.red : const Color(0xff004d4d),
                          () => Get.toNamed(RouteName.sessionPrescriptionScreen, arguments: session['id']),
                        ),
                        const SizedBox(width: 10),
                        _buildDashboardActionButton(
                          "TRANSCRIPTION",
                          Icons.record_voice_over_outlined,
                          const Color(0xffd7f3f5),
                          () => Get.toNamed(RouteName.sessionTranscriptionScreen, arguments: session['id']),
                          isSecondary: true,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardActionButton(String label, IconData icon, Color color, VoidCallback onTap, {bool isSecondary = false}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSecondary ? const Color(0xff004d4d) : Colors.white, size: 14),
              const SizedBox(width: 5),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isSecondary ? const Color(0xff004d4d) : Colors.white,
                ),
              ),
            ],
          ),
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
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            Icons.grid_view_rounded,
            "OVERVIEW",
            true,
            onTap: () {},
          ),
          _buildNavItem(
            Icons.history_rounded,
            "SESSIONS",
            false,
            onTap: () => Get.toNamed(RouteName.doctorSessionsScreen),
          ),
          _buildNavItem(
            Icons.people_outline_rounded,
            "COACHES",
            false,
            onTap: () {},
          ),
          _buildNavItem(
            Icons.settings_outlined,
            "ACCOUNT",
            false,
            onTap: () => Get.toNamed(RouteName.coachProfileScreen),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isSelected, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xff004d4d) : Colors.grey,
            size: 28,
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isSelected ? const Color(0xff004d4d) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotReminder() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xff004d4d).withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xff39d2d2).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Color(0xff39d2d2), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ADMIT CALMSCIOUS ASSISTANT",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d),
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  "Please admit the bot to enable AI-powered transcription and prescriptions.",
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension on CircleAvatar {
  Widget asWidget() => this;
}

class CircleAvatarWithBorder extends StatelessWidget {
  final double radius;
  final double borderWidth;
  final Color borderColor;
  final ImageProvider backgroundImage;

  const CircleAvatarWithBorder({
    super.key,
    required this.radius,
    required this.borderWidth,
    required this.borderColor,
    required this.backgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius + borderWidth,
      backgroundColor: borderColor,
      child: CircleAvatar(radius: radius, backgroundImage: backgroundImage),
    );
  }
}
