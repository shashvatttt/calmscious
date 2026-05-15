import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/transcription_controller.dart';

class SessionTranscriptionScreen extends StatelessWidget {
  final bool isEmbedded;
  const SessionTranscriptionScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TranscriptionController());

    Widget content = Column(
      children: [
        if (!isEmbedded) _buildAppBar(),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator(color: Color(0xff004d4d)));
            }
            if (controller.error.value.isNotEmpty) {
              return Center(
                child: Text(
                  controller.error.value,
                  style: GoogleFonts.inter(color: Colors.redAccent, fontSize: 14),
                ),
              );
            }
            if (controller.messages.isEmpty) {
              return Center(
                child: Text(
                  "No transcription recorded.",
                  style: GoogleFonts.inter(color: Colors.grey, fontSize: 14),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
              itemCount: controller.messages.length,
              itemBuilder: (context, index) {
                return _buildTimelineItem(controller.messages[index], index == controller.messages.length - 1);
              },
            );
          }),
        ),
      ],
    );

    if (isEmbedded) return content;

    return Scaffold(
      backgroundColor: const Color(0xfff8fcfc),
      body: SafeArea(
        child: content,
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
            icon: const Icon(Icons.arrow_back, color: Color(0xff004d4d)),
            onPressed: () => Get.back(),
          ),
          Text(
            "Session Transcription",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xff004d4d),
            ),
          ),
          const Icon(Icons.more_vert, color: Color(0xff004d4d)),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(Map<String, dynamic> message, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(message['image']),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message['role']?.toString() ?? '',
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xff004d4d).withOpacity(0.6)),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: message['role'] == 'Therapist' ? const Color(0xfff1f4f4) : Colors.white,
                    borderRadius: BorderRadius.only(
                      topRight: const Radius.circular(20),
                      bottomLeft: const Radius.circular(20),
                      bottomRight: const Radius.circular(20),
                      topLeft: message['role'] == 'Therapist' ? Radius.zero : const Radius.circular(20),
                    ),
                    boxShadow: message['role'] == 'Patient' 
                      ? [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]
                      : [],
                  ),
                  child: Text(
                    message['text']?.toString() ?? '',
                    style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff1a1c1e), height: 1.5),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message['time']?.toString() ?? '',
                  style: GoogleFonts.inter(fontSize: 10, color: Colors.grey.withOpacity(0.6)),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.wb_sunny_outlined, "TODAY", false),
          _buildNavItem(Icons.explore_outlined, "EXPLORE", false),
          _buildNavItem(Icons.edit_note, "JOURNAL", false),
          _buildNavItem(Icons.person, "PROFILE", true),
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xff2dd4bf),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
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
