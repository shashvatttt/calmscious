import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/prescription_controller.dart';
import '../main/main_screen.dart';

class PrescriptionScreen extends StatelessWidget {
  const PrescriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PrescriptionController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff004d4d)),
          onPressed: () => controller.onBack(),
        ),
        title: Text(
          'Session Summary',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xff004d4d)),
            onPressed: () {},
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xff004d4d)),
          );
        }

        if (controller.error.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xfffff3cd),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.hourglass_top_rounded,
                        size: 48, color: Color(0xfff59e0b)),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Summary Not Ready Yet',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff004d4d),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Your doctor is reviewing and preparing the session summary. Check back shortly.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 14, color: Colors.grey, height: 1.5),
                  ),
                ],
              ),
            ),
          );
        }

        if (controller.status.value != 'final') {
          return _buildPendingState();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── FINALIZED BADGE ──────────────────────────────────────────
              _buildFinalizedBadge(),
              const SizedBox(height: 20),

              // ── PROVIDER CARD ────────────────────────────────────────────
              _buildProviderCard(controller),
              const SizedBox(height: 28),

              // ── SESSION SUMMARY ──────────────────────────────────────────
              Obx(() {
                if (controller.sessionSummary.value.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel('Session Summary', icon: Icons.summarize_outlined),
                    const SizedBox(height: 12),
                    _buildMarkdownCard(controller.sessionSummary.value),
                    const SizedBox(height: 24),
                  ],
                );
              }),

              // ── FOCUS AREA ───────────────────────────────────────────────
              Obx(() {
                if (controller.focus.value.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel('Focus Area', icon: Icons.center_focus_strong_outlined),
                    const SizedBox(height: 12),
                    _buildInfoChip(controller.focus.value),
                    const SizedBox(height: 24),
                  ],
                );
              }),

              // ── DAILY EXERCISES ──────────────────────────────────────────
              Obx(() {
                if (controller.dailyExercises.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel('Daily Exercises', icon: Icons.self_improvement_outlined, badgeColor: const Color(0xff10b981)),
                    const SizedBox(height: 12),
                    _buildBulletList(controller.dailyExercises, const Color(0xff10b981)),
                    const SizedBox(height: 24),
                  ],
                );
              }),

              // ── WEEKLY PRACTICE ──────────────────────────────────────────
              Obx(() {
                if (controller.weeklyPractice.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel('Weekly Practice', icon: Icons.event_repeat_outlined, badgeColor: const Color(0xff6366f1)),
                    const SizedBox(height: 12),
                    _buildBulletList(controller.weeklyPractice, const Color(0xff6366f1)),
                    const SizedBox(height: 24),
                  ],
                );
              }),

              // ── LIFESTYLE GUIDANCE ───────────────────────────────────────
              Obx(() {
                if (controller.lifestyleGuidance.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel('Lifestyle Guidance', icon: Icons.tips_and_updates_outlined, badgeColor: const Color(0xfff59e0b)),
                    const SizedBox(height: 12),
                    _buildBulletList(controller.lifestyleGuidance, const Color(0xfff59e0b)),
                    const SizedBox(height: 24),
                  ],
                );
              }),

              // ── MEDICATIONS ──────────────────────────────────────────────
              Obx(() {
                if (controller.medications.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel('Medications', icon: Icons.medication_outlined, badgeColor: const Color(0xffef4444)),
                    const SizedBox(height: 12),
                    ...controller.medications.map((med) => _buildMedicationCard(med)),
                    const SizedBox(height: 24),
                  ],
                );
              }),

              // ── FOLLOW UP ────────────────────────────────────────────────
              Obx(() {
                if (controller.followUp.value.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel('Follow Up', icon: Icons.calendar_month_outlined),
                    const SizedBox(height: 12),
                    _buildFollowUpBanner(controller.followUp.value),
                    const SizedBox(height: 24),
                  ],
                );
              }),

              const SizedBox(height: 20),
            ],
          ),
        );
      }),
      bottomNavigationBar: MainScreen().customBottomNavigationBar,
    );
  }

  // ── FINALIZED BADGE ───────────────────────────────────────────────────────
  Widget _buildFinalizedBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff004d4d), Color(0xff00756f)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff004d4d).withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_rounded, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Summary Approved by Doctor',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'This is your finalized session summary.',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── PENDING STATE ─────────────────────────────────────────────────────────
  Widget _buildPendingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xfff5f3ff),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.pending_outlined, size: 56, color: Color(0xff8b5cf6)),
            ),
            const SizedBox(height: 24),
            Text(
              'Awaiting Doctor Review',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xff004d4d),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your doctor is reviewing the AI-generated summary from your session. It will appear here once approved.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 14, color: Colors.grey, height: 1.6),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xfff5f3ff),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(
                      color: Color(0xff8b5cf6), strokeWidth: 2.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Usually takes a few minutes',
                    style: GoogleFonts.inter(fontSize: 13, color: const Color(0xff6d28d9)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── PROVIDER CARD ─────────────────────────────────────────────────────────
  Widget _buildProviderCard(PrescriptionController controller) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Obx(
              () => Image.network(
                controller.providerImage.value,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 58, height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xffd7f3f5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.person, color: Color(0xff004d4d)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PROVIDER',
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff94a3b8),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 3),
              Obx(() => Text(
                controller.providerName.value,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff004d4d),
                ),
              )),
              Obx(() => Text(
                controller.providerTitle.value,
                style: GoogleFonts.inter(fontSize: 12, color: const Color(0xff64748b)),
              )),
            ],
          ),
        ],
      ),
    );
  }

  // ── SECTION LABEL ─────────────────────────────────────────────────────────
  Widget _buildSectionLabel(String title, {required IconData icon, Color? badgeColor}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: (badgeColor ?? const Color(0xff004d4d)).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: badgeColor ?? const Color(0xff004d4d)),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: const Color(0xff1a1c1e),
          ),
        ),
      ],
    );
  }

  // ── MARKDOWN CARD ─────────────────────────────────────────────────────────
  Widget _buildMarkdownCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: MarkdownBody(
        data: text,
        styleSheet: MarkdownStyleSheet(
          p: GoogleFonts.inter(fontSize: 14, color: const Color(0xff44474e), height: 1.6),
          h1: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
          h2: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
          listBullet: GoogleFonts.inter(fontSize: 14, color: const Color(0xff44474e)),
        ),
      ),
    );
  }

  // ── INFO CHIP ─────────────────────────────────────────────────────────────
  Widget _buildInfoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xffd7f3f5),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: const Color(0xff004d4d),
        ),
      ),
    );
  }

  // ── BULLET LIST ───────────────────────────────────────────────────────────
  Widget _buildBulletList(List<String> items, Color accentColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.asMap().entries.map((entry) {
          final isLast = entry.key == items.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 5),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    entry.value,
                    style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff44474e), height: 1.5),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── MEDICATION CARD ───────────────────────────────────────────────────────
  Widget _buildMedicationCard(Map<String, dynamic> med) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xfffff3f3),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.medication_outlined, color: Color(0xffef4444), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med['name'] ?? 'Medication',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff0f172a),
                  ),
                ),
                if (med['freq'] != null || med['dosage'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    med['freq'] ?? med['dosage'] ?? '',
                    style: GoogleFonts.inter(fontSize: 13, color: const Color(0xff64748b)),
                  ),
                ],
                if (med['instruction'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    med['instruction'],
                    style: GoogleFonts.inter(fontSize: 13, color: const Color(0xff64748b)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── FOLLOW UP BANNER ──────────────────────────────────────────────────────
  Widget _buildFollowUpBanner(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xffd7f3f5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_month_outlined, color: Color(0xff004d4d)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NEXT STEP',
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d).withOpacity(0.6),
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff004d4d),
                    height: 1.4,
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
