import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/goal_selection_controller.dart';

class GoalSelectionScreen extends StatelessWidget {
  const GoalSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GoalSelectionController());

    return Scaffold(
      backgroundColor: const Color(0xfff0f8f9),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 50),
              
              // Title
              Text(
                "What brings you to",
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xff1a1c1e),
                ),
              ),
              Text(
                "Calmscious?",
                style: GoogleFonts.dancingScript(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff004d4d),
                ),
              ),
              
              const SizedBox(height: 15),
              
              // Subtitle
              Text(
                "We will personalize recommendations\nbased on your goals",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: const Color(0xff44474e).withOpacity(0.7),
                  height: 1.4,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Grid of Goals
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: controller.goals.length,
                  itemBuilder: (context, index) {
                    final goal = controller.goals[index];
                    return Obx(() {
                      final isSelected = controller.selectedIndices.contains(index);
                      return GestureDetector(
                        onTap: () => controller.toggleSelection(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xffd7f3f5),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: isSelected ? const Color(0xff004d4d) : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Background Faded Icon
                              Positioned(
                                bottom: -20,
                                right: -10,
                                child: Icon(
                                  goal.bgIcon,
                                  size: 100,
                                  color: Colors.white.withOpacity(0.35),
                                ),
                              ),
                              
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Icon in Circle
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        goal.icon,
                                        color: const Color(0xff004d4d),
                                        size: 24,
                                      ),
                                    ),
                                    
                                    const Spacer(),
                                    
                                    // Title
                                    Text(
                                      goal.title,
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xff004d4d),
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              // Selection Tick
                              if (isSelected)
                                Positioned(
                                  top: 15,
                                  right: 15,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xff004d4d),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 18,
                                    ),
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
              
              // Continue Button
              Padding(
                padding: const EdgeInsets.only(bottom: 40.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () => controller.onContinue(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff004d4d),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 5,
                      shadowColor: Colors.black26,
                    ),
                    child: Text(
                      "Continue",
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
