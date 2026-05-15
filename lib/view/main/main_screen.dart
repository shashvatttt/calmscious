import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/main_controller.dart';
import '../home/home_view.dart';
import '../explore/explore_view.dart';
import '../profile/profile_view.dart';
import '../home/journal_dashboard_screen.dart';

class MainScreen extends StatelessWidget {
  MainScreen({super.key});

  final List<Widget> _screens = [
    const HomeView(),
    const ExploreView(),
    const JournalDashboardScreen(),
    const ProfileView(),
  ];

  Widget get customBottomNavigationBar {
    final controller = Get.find<MainController>();
    return Obx(() => Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, "TODAY", Icons.wb_sunny_rounded, controller),
          _buildNavItem(1, "EXPLORE", Icons.explore_outlined, controller),
          _buildNavItem(2, "JOURNAL", Icons.notes_outlined, controller),
          _buildNavItem(3, "PROFILE", Icons.person_outline, controller),
        ],
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<MainController>()) {
      Get.put(MainController());
    }

    return Scaffold(
      body: Obx(() {
        final controller = Get.find<MainController>();
        return _screens[controller.selectedIndex.value];
      }),
      bottomNavigationBar: customBottomNavigationBar,
    );
  }

  Widget _buildNavItem(int index, String label, IconData icon, MainController controller) {
    final isSelected = controller.selectedIndex.value == index;
    final color = isSelected ? const Color(0xff39d2d2) : const Color(0xff94a3b8);

    return GestureDetector(
      onTap: () => controller.changeTabIndex(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xff39d2d2).withOpacity(0.2) : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
