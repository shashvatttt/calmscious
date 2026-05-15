import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../res/routes/routes_name.dart';
import '../../view_model/client_details_controller.dart';

class ClientDetailsScreen extends StatelessWidget {
  const ClientDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ClientDetailsController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fcfc),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildDescription(),
                    const SizedBox(height: 30),
                    _buildSearchAndFilter(controller),
                    const SizedBox(height: 30),
                    _buildClientList(controller),
                    const SizedBox(height: 20),
                    _buildOnboardCard(),
                    const SizedBox(height: 40),
                    _buildQuote(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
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
            "client Details",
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

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.only(right: 40.0),
      child: Text(
        "Review your active clients and monitor their holistic growth through integrated session insights.",
        style: GoogleFonts.inter(
          fontSize: 14,
          color: const Color(0xff44474e).withOpacity(0.8),
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter(ClientDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: TextField(
            onChanged: controller.onSearchChanged,
            decoration: InputDecoration(
              hintText: "Search by name or session focus...",
              hintStyle: GoogleFonts.inter(fontSize: 14, color: Colors.grey.withOpacity(0.6)),
              icon: const Icon(Icons.search, color: Colors.grey),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xffd7f3f5),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            "FILTER",
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: const Color(0xff004d4d),
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClientList(ClientDetailsController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(color: Color(0xff004d4d)),
          ),
        );
      }
      if (controller.errorMessage.value.isNotEmpty) {
        return Center(
          child: Padding(
             padding: const EdgeInsets.all(20.0),
             child: Text(controller.errorMessage.value, style: const TextStyle(color: Colors.red)),
          )
        );
      }
      if (controller.clients.isEmpty) {
        return const Center(
          child: Padding(
             padding: EdgeInsets.all(20.0),
             child: Text("No clients found.", style: TextStyle(color: Colors.grey)),
          )
        );
      }

      return Column(
        children: controller.clients.map((client) => _buildClientCard(client)).toList(),
      );
    });
  }

  Widget _buildClientCard(Map<String, dynamic> client) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: NetworkImage(client['image']?.toString() ?? ''),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          client['name']?.toString() ?? '',
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                        ),
                        const Icon(Icons.more_vert, color: Colors.grey, size: 20),
                      ],
                    ),
                    Text(
                      "Age: ${client['age']}",
                      style: GoogleFonts.inter(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xfff8fcfc),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.spa_outlined, color: Color(0xff004d4d), size: 16),
                    const SizedBox(width: 8),
                    Text(
                      "ACTIVE FOCUS",
                      style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xff004d4d), letterSpacing: 1),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  client['focus']?.toString() ?? '',
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xff004d4d)),
                ),
                const SizedBox(height: 15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (client['progress'] as num?)?.toDouble() ?? 0.0,
                    backgroundColor: Colors.grey.withOpacity(0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xff004d4d)),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    "${(client['progress'] * 100).toInt()}% Journey Complete",
                    style: GoogleFonts.inter(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () => Get.toNamed(RouteName.sessionDetailsScreen),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff004d4d),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 0,
              ),
              child: Text(
                "Track Progress",
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOnboardCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: const Color(0xfff8fcfc),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.withOpacity(0.1), style: BorderStyle.none), // Mocking the dashed look
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
              ],
            ),
            child: const Icon(Icons.add, color: Color(0xff004d4d), size: 30),
          ),
          const SizedBox(height: 20),
          Text(
            "Onboard New Client",
            style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              "Expand your practice and guide new journeys.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 14, color: Colors.grey),
            ),
          ),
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
            Text(
              "\"The greatest therapy is friendship and love.\"",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Colors.grey.withOpacity(0.6),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "— Hubert H. Humphrey",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.withOpacity(0.6),
                fontWeight: FontWeight.w500,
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
          _buildNavItem(Icons.people_rounded, "CLIENTS", true),
          _buildNavItem(Icons.calendar_today_rounded, "SESSIONS", false),
          _buildNavItem(Icons.bar_chart_rounded, "INSIGHTS", false),
          _buildNavItem(Icons.settings_outlined, "SETTINGS", false),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isSelected) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: isSelected ? const Color(0xff004d4d) : Colors.grey, size: 28),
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
    );
  }
}
