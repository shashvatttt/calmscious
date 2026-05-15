import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../res/routes/routes_name.dart';
import '../../view_model/course_details_controller.dart';

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CourseDetailsController());

    return Scaffold(
      backgroundColor: const Color(0xfff1fafa),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImmersiveHeader(controller),
                const SizedBox(height: 50),
                _buildOverview(controller),
                const SizedBox(height: 30),
                _buildWhatIncluded(controller),
                const SizedBox(height: 100),
              ],
            ),
          ),
          _buildAppBar(),
          _buildJoinNowBar(controller),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
          onPressed: () => Get.back(),
        ),
      ),
    );
  }

  Widget _buildImmersiveHeader(CourseDetailsController controller) {
    return Stack(
      children: [
        Obx(() => Container(
          height: 480,
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(controller.bannerImage.value),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.1),
                  const Color(0xff39d2d2).withOpacity(0.7),
                  const Color(0xff39d2d2),
                ],
                stops: const [0, 0.4, 0.8, 1],
              ),
            ),
          ),
        )),
        Positioned(
          bottom: 60,
          left: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "MASTERCLASS",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Obx(() => Text(
                controller.title.value,
                style: GoogleFonts.inter(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.1,
                ),
              )),
              const SizedBox(height: 5),
              Obx(() => Text(
                "by ${controller.instructor.value}",
                style: GoogleFonts.inter(
                  fontSize: 18,
                  color: Colors.white.withOpacity(0.8),
                ),
              )),
            ],
          ),
        ),
        Positioned(
          bottom: -40,
          left: 25,
          right: 25,
          child: _buildStatsCard(controller),
        ),
      ],
      clipBehavior: Clip.none,
    );
  }

  Widget _buildStatsCard(CourseDetailsController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 30, offset: const Offset(0, 15)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Obx(() => _buildStatItem(Icons.timer_outlined, "DURATION", controller.duration.value)),
          _buildStatDivider(),
          Obx(() => _buildStatItem(Icons.bar_chart_outlined, "LEVEL", controller.level.value)),
          _buildStatDivider(),
          Obx(() => _buildStatItem(Icons.language_outlined, "LANGUAGE", controller.language.value)),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xff004d4d), size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xff64748b)),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(height: 40, width: 1, color: Colors.grey.withOpacity(0.1));
  }

  Widget _buildOverview(CourseDetailsController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Course Overview",
            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
          ),
          const SizedBox(height: 20),
          Obx(() => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: controller.overviewParagraphs.map((para) => Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Text(
                para,
                style: GoogleFonts.inter(fontSize: 15, color: const Color(0xff44474e), height: 1.6),
              ),
            )).toList(),
          )),
        ],
      ),
    );
  }

  Widget _buildWhatIncluded(CourseDetailsController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "What's included",
            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
          ),
          const SizedBox(height: 20),
          _buildIncludedWideCard(controller.includedItems[0]),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(child: _buildIncludedGridCard(controller.includedItems[1])),
              const SizedBox(width: 15),
              Expanded(child: _buildIncludedGridCard(controller.includedItems[2])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIncludedWideCard(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xffd7f3f5),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Color(0xff004d4d), shape: BoxShape.circle),
            child: Icon(_getIcon(item['icon'] ?? ''), color: Colors.white, size: 24),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] ?? '',
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                ),
                Text(
                  item['subtitle'] ?? '',
                  style: GoogleFonts.inter(fontSize: 12, color: const Color(0xff004d4d).withOpacity(0.6)),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: const Color(0xff004d4d).withOpacity(0.4)),
        ],
      ),
    );
  }

  Widget _buildIncludedGridCard(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xffe2e8f0).withOpacity(0.5),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_getIcon(item['icon'] ?? ''), color: const Color(0xff004d4d), size: 24),
          const SizedBox(height: 20),
          Text(
            item['title'] ?? '',
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
          ),
          const SizedBox(height: 4),
          Text(
            item['subtitle'] ?? '',
            style: GoogleFonts.inter(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String key) {
    switch (key) {
      case 'air': return Icons.air;
      case 'menu_book': return Icons.menu_book;
      case 'groups': return Icons.groups;
      default: return Icons.star;
    }
  }

  Widget _buildJoinNowBar(CourseDetailsController controller) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 100,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5)),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: () {
              controller.addToCart();
              Get.toNamed(RouteName.addBooksScreen);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff004d4d),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            child: Obx(() => Text(
              "Continue Booking  •  ₹${controller.price.value.toStringAsFixed(2)}",
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            )),
          ),
        ),
      ),
    );
  }
}
