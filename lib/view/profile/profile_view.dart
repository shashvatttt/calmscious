import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/profile_controller.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(10.0),
          child: CircleAvatar(
            radius: 15,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=Rekha'),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Color(0xff004d4d)),
            onPressed: () => controller.onSettings(),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // Profile Header
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xff004d4d), width: 2),
                  ),
                  child: const CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage('https://i.pravatar.cc/300?u=RekhaGupta'),
                  ),
                ),
                Positioned(
                  bottom: 5,
                  right: 5,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xff064e3b),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_circle, color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              controller.userName,
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xff004d4d),
              ),
            ),
            Text(
              controller.joinDate,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xff64748b),
                letterSpacing: 1.2,
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Stats Section
            _buildMainStat(
              label: "MINDFUL MINUTES",
              value: controller.mindfulMinutes,
              icon: Icons.timer_outlined,
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildSecondaryStat(
                    label: "STREAK",
                    value: controller.streakDays,
                    icon: Icons.bolt,
                    color: const Color(0xffd1f5f9),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildSecondaryStat(
                    label: "SESSIONS",
                    value: controller.sessionsCount,
                    icon: Icons.air,
                    color: const Color(0xfff1f5f9),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 40),
            
            // My Activity (Calendar View)
            _buildSectionHeader("My Activity", onAction: () {}),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "September 2023",
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xff0f172a),
                        ),
                      ),
                      const Row(
                        children: [
                          Icon(Icons.chevron_left, size: 20),
                          SizedBox(width: 10),
                          Icon(Icons.chevron_right, size: 20),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Table(
                    children: [
                      _buildCalendarHeader(),
                      _buildCalendarRow(["28", "29", "30", "31", "1", "2", "3"], activeIndices: [4, 5, 6]),
                      _buildCalendarRow(["4", "5", "6", "7", "8", "9", "10"], activeIndices: [0, 1, 3]),
                      _buildCalendarRow(["11", "12", "13", "14", "15", "16", "17"], activeIndices: [0, 1]),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // My Courses
            _buildSectionHeader("My Courses"),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controller.myCourses.length,
                itemBuilder: (context, index) {
                  final course = controller.myCourses[index];
                  return _buildCourseCard(course, controller);
                },
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Recent Sessions
            _buildSectionHeader("Recent Sessions", onAction: () => controller.onSessionsSelected()),
            const SizedBox(height: 20),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.recentSessions.length,
              itemBuilder: (context, index) {
                final session = controller.recentSessions[index];
                return _buildRecentSessionCard(session);
              },
            ),
            const SizedBox(height: 30),

            // Logout Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () => controller.onLogout(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xfffee2e2),
                  foregroundColor: const Color(0xff991b1b),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: Color(0xfffecaca)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      "Logout",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onAction}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        if (onAction != null)
          Text(
            "View Details",
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xff64748b),
            ),
          ),
      ],
    );
  }

  Widget _buildMainStat({required String label, required String value, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
      decoration: BoxDecoration(
        color: const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff94a3b8),
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff004d4d),
                ),
              ),
            ],
          ),
          Icon(icon, color: const Color(0xffcbd5e1), size: 45),
        ],
      ),
    );
  }

  Widget _buildSecondaryStat({required String label, required String value, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xff004d4d), size: 20),
          const SizedBox(height: 15),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: const Color(0xff94a3b8),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xff004d4d),
            ),
          ),
        ],
      ),
    );
  }

  TableRow _buildCalendarHeader() {
    final days = ["MO", "TU", "WE", "TH", "FR", "SA", "SU"];
    return TableRow(
      children: days.map((day) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          day,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 10,
            color: const Color(0xff94a3b8),
          ),
        ),
      )).toList(),
    );
  }

  TableRow _buildCalendarRow(List<String> days, {List<int> activeIndices = const []}) {
    return TableRow(
      children: List.generate(7, (index) {
        final isActive = activeIndices.contains(index);
        final isSelected = days[index] == "3"; // Hardcoded mockup selection
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xff064e3b) : (isActive ? const Color(0xffd1f5f9) : Colors.transparent),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(8),
            child: Text(
              days[index],
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : (isActive ? const Color(0xff004d4d) : const Color(0xffcbd5e1)),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCourseCard(Map<String, String> course, ProfileController controller) {
    return GestureDetector(
      onTap: () => controller.onCourseSelected(),
      child: Container(
        width: 250,
        margin: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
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
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                  child: Image.network(course['image']!, height: 120, width: double.infinity, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, size: 10, color: Color(0xff004d4d)),
                        const SizedBox(width: 4),
                        Text(
                          course['status']!,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xff004d4d),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course['title']!,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff004d4d),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Master the art of intentional breathing and stillness in 7 days.",
                    style: GoogleFonts.inter(fontSize: 10, color: const Color(0xff64748b)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 15),
                  LinearProgressIndicator(
                    value: double.parse(course['progress']!),
                    backgroundColor: const Color(0xfff1f5f9),
                    color: const Color(0xff004d4d),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${(double.parse(course['progress']!) * 100).toInt()}% COMPLETE",
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff94a3b8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSessionCard(Map<String, String> session) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xffd1f5f9).withOpacity(0.4),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              session['icon'] == 'waves' ? Icons.waves : Icons.wb_sunny_outlined,
              color: const Color(0xff004d4d),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session['title']!,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff0f172a),
                  ),
                ),
                Text(
                  "With ${session['coach']} • ${session['date']}",
                  style: GoogleFonts.inter(fontSize: 11, color: const Color(0xff64748b)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xffd1f5f9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "BOOK\nAGAIN",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: const Color(0xff004d4d),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
