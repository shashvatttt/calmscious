import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../res/routes/routes_name.dart';
import '../../view_model/home_controller.dart';
import '../../view_model/patient_appointments_controller.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    final sessionController = Get.put(PatientAppointmentsController(), permanent: true);

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundImage: NetworkImage('https://i.pravatar.cc/100?u=Arsh'),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Good Afternoon,",
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: const Color(0xff64748b),
                        ),
                      ),
                      Text(
                        "Arsh!",
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xff0f172a),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.notifications_outlined, color: Color(0xff0f172a)),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              // Mood Selector
              Text(
                "How are you feeling today ?",
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff0f172a),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.moods.length,
                  itemBuilder: (context, index) {
                    final mood = controller.moods[index];
                    return Obx(() {
                      final isSelected = controller.selectedMoodIndex.value == index;
                      return GestureDetector(
                        onTap: () => controller.selectMood(index),
                        child: Container(
                          width: 65,
                          margin: const EdgeInsets.only(right: 15),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xff39d2d2).withOpacity(0.1) : Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: isSelected ? const Color(0xff39d2d2) : Colors.transparent,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(mood['emoji'] as IconData, color: isSelected ? const Color(0xff39d2d2) : const Color(0xff0f172a)),
                              const SizedBox(height: 5),
                              Text(
                                mood['label'] as String,
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: isSelected ? const Color(0xff39d2d2) : const Color(0xff64748b),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Wellness Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xff39d2d2), const Color(0xff004d4d)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "GUIDED WELLNESS",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withOpacity(0.8),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "1 on 1 Sessions",
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Get.toNamed(RouteName.selectServiceScreen),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xff004d4d),
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text("Book Now"),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),

              // My Sessions Section
              _buildMySessionsSection(),

              const SizedBox(height: 30),
              
              // Popular on Calmscious
              _buildSectionHeader("Popular on Calmicious", onTap: () => Get.toNamed(RouteName.allCoursesScreen)),
              const SizedBox(height: 15),
              SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.popularSessions.length,
                  itemBuilder: (context, index) {
                    final session = controller.popularSessions[index];
                    return _buildHorizontalCard(session);
                  },
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Live Sessions
              _buildSectionHeader("Live sessions", onTap: () => Get.toNamed(RouteName.liveSessionsScreen)),
              const SizedBox(height: 15),
              SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.liveSessions.length,
                  itemBuilder: (context, index) {
                    final session = controller.liveSessions[index];
                    return _buildHorizontalCard(session, isLive: session['isLive'] == 'true');
                  },
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Calming Music
              _buildSectionHeader("Calming music", onTap: () => Get.toNamed(RouteName.vibrationalArchiveScreen)),
              const SizedBox(height: 15),
              SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.calmingMusic.length,
                  itemBuilder: (context, index) {
                    final music = controller.calmingMusic[index];
                    return _buildMusicCard(music);
                  },
                ),
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ── MY SESSIONS SECTION ───────────────────────────────────────────────────
  Widget _buildMySessionsSection() {
    final sessionController = Get.find<PatientAppointmentsController>();

    return Column(
      children: [
        _buildSectionHeader("My Sessions", onTap: () => Get.toNamed(RouteName.patientAppointmentsScreen)),
        const SizedBox(height: 15),
        Obx(() {
          if (sessionController.isLoading.value) {
            return const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator(color: Color(0xff004d4d))),
            );
          }

          final allSessions = [
            ...sessionController.upcomingAppointments,
            ...sessionController.pastAppointments.take(3), // Show a few past ones
          ];

          if (allSessions.isEmpty) {
            return _buildEmptySessionsPlaceholder();
          }

          return SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: allSessions.length,
              itemBuilder: (context, index) {
                final apt = allSessions[index];
                final isPast = sessionController.pastAppointments.contains(apt);
                return _buildHomeSessionCard(apt, isPast);
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildHomeSessionCard(dynamic apt, bool isPast) {
    final startTime = DateTime.tryParse(apt.startTime)?.toLocal();
    final formattedDate = startTime != null ? DateFormat('EEE, MMM d').format(startTime) : 'Unknown Date';
    final formattedTime = startTime != null ? DateFormat('hh:mm a').format(startTime) : '-';

    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 15, bottom: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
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
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xffd7f3f5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.person, color: Color(0xff004d4d), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      apt.doctorName ?? "Consultant",
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xff1a1c1e)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$formattedDate • $formattedTime',
                      style: GoogleFonts.inter(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (!isPast)
                _buildMiniStatusChip(apt.status)
            ],
          ),
          const Spacer(),
          if (isPast)
            Row(
              children: [
                Expanded(
                  child: _buildMiniActionButton(
                    "TRANSCRIPT",
                    Icons.message_outlined,
                    const Color(0xff004d4d),
                    () => Get.toNamed(RouteName.sessionTranscriptionScreen, arguments: apt.id),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMiniActionButton(
                    "SUMMARY",
                    Icons.assignment_outlined,
                    apt.status == 'FINALIZED' ? const Color(0xff39d2d2) : Colors.grey.shade400,
                    () => Get.toNamed(RouteName.prescriptionScreen, arguments: apt.id),
                  ),
                ),
              ],
            )
          else if (apt.status == 'CONFIRMED' && apt.meetLink != null)
            SizedBox(
              width: double.infinity,
              height: 34,
              child: ElevatedButton(
                onPressed: () async {
                  final url = Uri.parse(apt.meetLink!);
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff39d2d2),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  "JOIN NOW",
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            )
          else
            Text(
              "Awaiting confirmation or meeting link",
              style: GoogleFonts.inter(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }

  Widget _buildMiniStatusChip(String status) {
    Color color = Colors.orange;
    if (status == 'CONFIRMED') color = Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(
        status == 'CONFIRMED' ? "BOOKED" : "PENDING",
        style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Widget _buildMiniActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 10),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySessionsPlaceholder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today_outlined, color: Color(0xff004d4d), size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              "No active sessions. Start your wellness journey today!",
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
          TextButton(
            onPressed: () => Get.toNamed(RouteName.selectServiceScreen),
            child: Text("Book", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xff39d2d2))),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xff0f172a),
          ),
        ),
        if (onTap != null)
          GestureDetector(
            onTap: onTap,
            child: Text(
              "See All",
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xff64748b),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHorizontalCard(Map<String, String> data, {bool isLive = false}) {
    return GestureDetector(
      onTap: () => Get.toNamed(RouteName.courseDetailsScreen),
      child: Container(
        width: 250,
        margin: const EdgeInsets.only(right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(
                  image: NetworkImage(data['image']!),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  if (isLive)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Live",
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Icon(Icons.lock_outline, color: Colors.white.withOpacity(0.8), size: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              data['title']!,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xff0f172a),
              ),
            ),
            Text(
              data['subtitle']!,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xff64748b),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMusicCard(Map<String, String> data) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              image: DecorationImage(
                image: NetworkImage(data['image']!),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data['title']!,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xff0f172a),
            ),
          ),
          Text(
            data['details']!,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: const Color(0xff64748b),
            ),
          ),
        ],
      ),
    );
  }
}
