import 'package:calmscious/res/routes/routes_name.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../view_model/patient_appointments_controller.dart';
import '../main/main_screen.dart';

class PatientAppointmentsScreen extends StatelessWidget {
  const PatientAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PatientAppointmentsController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fcfc),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(controller),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xff004d4d)),
                  );
                }

                if (controller.errorMessage.value.isNotEmpty) {
                  return _buildError(controller);
                }

                if (controller.upcomingAppointments.isEmpty && controller.pastAppointments.isEmpty) {
                  return _buildEmpty();
                }

                return DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xfff1f4f4),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: TabBar(
                            indicator: BoxDecoration(
                              color: const Color(0xff004d4d),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            labelColor: Colors.white,
                            unselectedLabelColor: const Color(0xff64748b),
                            dividerColor: Colors.transparent,
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
                            tabs: const [
                              Tab(text: "UPCOMING"),
                              Tab(text: "PAST SESSION"),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _buildAppointmentList(controller.upcomingAppointments, isPast: false),
                            _buildAppointmentList(controller.pastAppointments, isPast: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: MainScreen().customBottomNavigationBar,
    );
  }

  // ── APP BAR ───────────────────────────────────────────────────────────────
  Widget _buildAppBar(PatientAppointmentsController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xff44474e)),
            onPressed: () => Get.back(),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Sessions',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d),
                  ),
                ),
                Obx(() {
                  final total = controller.upcomingAppointments.length + controller.pastAppointments.length;
                  return Text(
                    '$total total appointments',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── APPOINTMENT LIST ──────────────────────────────────────────────────────
  Widget _buildAppointmentList(List appointments, {required bool isPast}) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xfff1f4f4),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.calendar_today_outlined, size: 40, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 16),
            Text(
              "No sessions found.",
              style: GoogleFonts.inter(color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xff004d4d),
      onRefresh: () async => Get.find<PatientAppointmentsController>().fetchAppointments(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          return _buildAppointmentCard(appointments[index], isPast);
        },
      ),
    );
  }

  // ── APPOINTMENT CARD ──────────────────────────────────────────────────────
  Widget _buildAppointmentCard(dynamic apt, bool isPast) {
    final startTimeStr = apt.startTime.endsWith('Z') ? apt.startTime.substring(0, apt.startTime.length - 1) : apt.startTime;
    final startTime = DateTime.tryParse(startTimeStr);
    final formattedDate = startTime != null ? DateFormat('EEE, MMM d').format(startTime) : 'Unknown Date';
    final formattedTime = startTime != null ? DateFormat('hh:mm a').format(startTime) : '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Avatar ───────────────────────────────────────────────────────
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xffd7f3f5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(Icons.person, color: Color(0xff004d4d), size: 28),
            ),
          ),
          const SizedBox(width: 14),

          // ── Session Info ──────────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  apt.doctorName ?? "Doctor/Consultant",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff1a1c1e),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  apt.serviceName ?? "Counselling Session",
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '$formattedDate  $formattedTime',
                      style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                if (!isPast && apt.status == 'CONFIRMED' && apt.meetLink != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () async {
                        final url = Uri.parse(apt.meetLink!);
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff39d2d2),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        "JOIN SESSION",
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),

          // ── Right Actions / Status ────────────────────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.more_vert, color: Color(0xff64748b), size: 20),
                onSelected: (value) {
                  if (value == 'download') {
                    Get.find<PatientAppointmentsController>().downloadReceipt(apt.id);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'download',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.file_download_outlined, size: 18, color: Color(0xff004d4d)),
                        const SizedBox(width: 8),
                        Text(
                          "Download Invoice",
                          style: GoogleFonts.inter(fontSize: 12, color: const Color(0xff1a1c1e)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (isPast)
                _buildPastActions(apt)
              else
                _buildStatusChip(apt.status, startTime),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status, DateTime? startTime) {
    Color color = Colors.grey;
    String label = status;

    if (status == 'CONFIRMED') {
      color = Colors.green;
      label = "BOOKED";
    } else if (status == 'CREATED') {
      color = Colors.orange;
      label = "PENDING";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildPastActions(dynamic apt) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildActionButton(
          "TRANSCRIPTION",
          Icons.message_outlined,
          const Color(0xff004d4d),
          () => Get.toNamed(RouteName.sessionTranscriptionScreen, arguments: apt.id),
        ),
        const SizedBox(height: 8),
        _buildActionButton(
          "PRESCRIPTION",
          Icons.assignment_outlined,
          apt.status == 'FINALIZED' ? const Color(0xff39d2d2) : Colors.grey.shade400,
          () => Get.toNamed(RouteName.prescriptionScreen, arguments: apt.id),
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 14),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 8,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xffd7f3f5).withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.history_rounded, size: 64, color: Color(0xff004d4d)),
          ),
          const SizedBox(height: 20),
          Text(
            'No Sessions Yet',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xff004d4d),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your session history will appear here\nonce meetings are completed.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildError(PatientAppointmentsController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 60, color: Colors.red),
          const SizedBox(height: 12),
          Text(controller.errorMessage.value, style: GoogleFonts.inter(color: Colors.grey)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: controller.fetchAppointments,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff004d4d)),
            child: Text('Retry', style: GoogleFonts.inter(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

