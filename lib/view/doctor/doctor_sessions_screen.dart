import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../res/routes/routes_name.dart';
import '../../view_model/doctor_sessions_controller.dart';

class DoctorSessionsScreen extends StatelessWidget {
  const DoctorSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DoctorSessionsController());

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

                final hasPending = controller.pendingReviewSessions.isNotEmpty;
                final hasFinalized = controller.finalizedSessions.isNotEmpty;
                final hasUpcoming = controller.upcomingSessions.isNotEmpty;

                if (!hasPending && !hasFinalized && !hasUpcoming) {
                  return _buildEmpty();
                }

                return RefreshIndicator(
                  color: const Color(0xff004d4d),
                  onRefresh: controller.refresh,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    children: [
                      // ── ACTION REQUIRED banner ──────────────────────────────
                      if (hasPending) ...[
                        _buildActionRequiredBanner(controller.pendingReviewSessions.length),
                        const SizedBox(height: 10),
                        ...controller.pendingReviewSessions.map(
                          (s) => _buildSessionCard(s, isPending: true),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── UPCOMING ────────────────────────────────────────────
                      if (hasUpcoming) ...[
                        _buildSectionHeader('Upcoming Sessions', Icons.calendar_today_outlined),
                        const SizedBox(height: 10),
                        ...controller.upcomingSessions.map(
                          (s) => _buildSessionCard(s, isPending: false, isUpcoming: true),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── FINALIZED ───────────────────────────────────────────
                      if (hasFinalized) ...[
                        _buildSectionHeader('Completed & Finalized', Icons.check_circle_outline),
                        const SizedBox(height: 10),
                        ...controller.finalizedSessions.map(
                          (s) => _buildSessionCard(s, isPending: false, isFinalized: true),
                        ),
                        const SizedBox(height: 20),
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

  // ── APP BAR ───────────────────────────────────────────────────────────────
  Widget _buildAppBar(DoctorSessionsController controller) {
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
                  'Session History',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d),
                  ),
                ),
                Obx(() {
                  final total = controller.pendingReviewSessions.length +
                      controller.finalizedSessions.length +
                      controller.upcomingSessions.length;
                  return Text(
                    '$total total sessions',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                  );
                }),
              ],
            ),
          ),
          Obx(() {
            if (controller.pendingReviewSessions.isNotEmpty) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.pending_actions, color: Colors.red, size: 16),
                    const SizedBox(width: 5),
                    Text(
                      '${controller.pendingReviewSessions.length} Pending',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  // ── ACTION REQUIRED BANNER ────────────────────────────────────────────────
  Widget _buildActionRequiredBanner(int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xffff6b6b), Color(0xffee5a24)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xffee5a24).withOpacity(0.25),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.pending_actions, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count Sessions Need Review',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Review AI prescription drafts & finalize for patients',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withOpacity(0.85)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── SECTION HEADER ────────────────────────────────────────────────────────
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xff004d4d)),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
      ],
    );
  }

  // ── SESSION CARD ──────────────────────────────────────────────────────────
  Widget _buildSessionCard(
    Map<String, dynamic> session, {
    required bool isPending,
    bool isFinalized = false,
    bool isUpcoming = false,
  }) {
    return GestureDetector(
      onTap: () {
        if (!isUpcoming) {
          Get.toNamed(RouteName.sessionDetailsScreen, arguments: session['id']);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: isPending
              ? Border.all(color: Colors.red.withOpacity(0.3), width: 1.5)
              : Border.all(color: Colors.transparent),
          boxShadow: [
            BoxShadow(
              color: isPending
                  ? Colors.red.withOpacity(0.06)
                  : Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // ── Avatar / Status icon ─────────────────────────────────────
            Stack(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _avatarBg(isPending, isFinalized, isUpcoming),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      _initials(session['patientName'] ?? 'P'),
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _avatarFg(isPending, isFinalized),
                      ),
                    ),
                  ),
                ),
                if (isPending)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),

            // ── Session info ──────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session['patientName'] ?? 'Patient',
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
                    session['serviceName'] ?? 'Therapy Session',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${session['date']}  ${session['time']}',
                        style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // ── Status chip / CTA ────────────────────────────────────────
            _buildStatusChip(isPending: isPending, isFinalized: isFinalized, isUpcoming: isUpcoming, appointmentId: session['id'], meetLink: session['meetLink']),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip({
    required bool isPending,
    required bool isFinalized,
    required bool isUpcoming,
    required String appointmentId,
    String? meetLink,
  }) {
    if (isUpcoming) {
      if (meetLink != null && meetLink.toString().isNotEmpty) {
        return GestureDetector(
          onTap: () async {
            final url = Uri.parse(meetLink.toString());
            if (await canLaunchUrl(url)) {
              await launchUrl(url, mode: LaunchMode.externalApplication);
            } else {
              Get.snackbar("Error", "Could not launch meeting link");
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xff39d2d2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.videocam, color: Colors.white, size: 16),
                const SizedBox(height: 3),
                Text(
                  'JOIN',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xffd7f3f5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_today, color: Color(0xff004d4d), size: 16),
            const SizedBox(height: 3),
            Text(
              'SOON',
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: const Color(0xff004d4d),
              ),
            ),
          ],
        ),
      );
    }

    // For Pending/Finalized/Completed sessions, show the two action buttons
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildActionButton(
          "TRANSCRIPTION",
          Icons.message_outlined,
          const Color(0xff004d4d),
          () => Get.toNamed(RouteName.sessionTranscriptionScreen, arguments: appointmentId),
        ),
        const SizedBox(height: 8),
        _buildActionButton(
          "PRESCRIPTION",
          Icons.assignment_outlined,
          isPending ? Colors.red : const Color(0xff39d2d2),
          () => Get.toNamed(RouteName.sessionPrescriptionScreen, arguments: appointmentId),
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

  // ── EMPTY STATE ───────────────────────────────────────────────────────────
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

  Widget _buildError(DoctorSessionsController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 60, color: Colors.red),
          const SizedBox(height: 12),
          Text(controller.errorMessage.value,
              style: GoogleFonts.inter(color: Colors.grey)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: controller.refresh,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff004d4d)),
            child: Text('Retry', style: GoogleFonts.inter(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── BOTTOM NAV ────────────────────────────────────────────────────────────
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
          _buildNavItem(Icons.grid_view_rounded, 'OVERVIEW', false,
              onTap: () => Get.back()),
          _buildNavItem(Icons.history_rounded, 'SESSIONS', true, onTap: () {}),
          _buildNavItem(Icons.people_outline_rounded, 'COACHES', false, onTap: () {}),
          _buildNavItem(Icons.settings_outlined, 'ACCOUNT', false,
              onTap: () => Get.toNamed(RouteName.coachProfileScreen)),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isSelected,
      {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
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
                  Text(label,
                      style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xff004d4d))),
                ],
              ),
            )
          else ...[
            Icon(icon, color: Colors.grey, size: 26),
            const SizedBox(height: 5),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          ],
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'P';
  }

  Color _avatarBg(bool isPending, bool isFinalized, bool isUpcoming) {
    if (isPending) return Colors.red.shade50;
    if (isFinalized) return const Color(0xffe8f5e9);
    return const Color(0xffd7f3f5);
  }

  Color _avatarFg(bool isPending, bool isFinalized) {
    if (isPending) return Colors.red;
    if (isFinalized) return const Color(0xff2e7d32);
    return const Color(0xff004d4d);
  }
}
