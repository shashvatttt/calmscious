import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/profile_setup_controller.dart';

class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileSetupController());

    return Scaffold(
      backgroundColor: const Color(0xfff0f8f9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 50),
              
              // Title
              Text(
                "Tell us about yourself",
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xff1a1c1e),
                  height: 1.2,
                ),
              ),
              
              const SizedBox(height: 15),
              
              // Subtitle
              Text(
                "Let's begin your journey toward inner peace. We use this to personalize your restorative experience.",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: const Color(0xff44474e).withOpacity(0.7),
                  height: 1.5,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Name Field
              _buildInputField(
                label: "Name*",
                hint: "Enter your full name",
                controller: controller.nameController,
              ),
              
              const SizedBox(height: 25),
              
              // DOB Field
              GestureDetector(
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: Color(0xff004d4d),
                            onPrimary: Colors.white,
                            onSurface: Color(0xff004d4d),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (pickedDate != null) {
                    controller.selectedDate = pickedDate;
                    controller.dobController.text = "${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}";
                  }
                },
                child: AbsorbPointer(
                  child: _buildInputField(
                    label: "Date of birth*",
                    hint: "dd/mm/yyyy",
                    controller: controller.dobController,
                    keyboardType: TextInputType.datetime,
                  ),
                ),
              ),
              
              const SizedBox(height: 25),

              // Gender Field
              Text(
                "Gender*",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xff44474e),
                ),
              ),
              const SizedBox(height: 10),
              Obx(() => Row(
                children: [
                  _buildGenderOption("Male", controller),
                  const SizedBox(width: 15),
                  _buildGenderOption("Female", controller),
                  const SizedBox(width: 15),
                  _buildGenderOption("Other", controller),
                ],
              )),
              
              const SizedBox(height: 60),
              
              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value ? null : () => controller.onContinue(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff004d4d),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5,
                    shadowColor: Colors.black26,
                  ),
                  child: controller.isLoading.value 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        "Continue",
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                )),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xff44474e),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: const Color(0xffd7f3f5),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Center(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              cursorColor: const Color(0xff004d4d),
              style: GoogleFonts.inter(
                fontSize: 18,
                color: const Color(0xff004d4d),
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.inter(
                  color: const Color(0xff004d4d).withOpacity(0.5),
                  fontSize: 16,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderOption(String gender, ProfileSetupController controller) {
    bool isSelected = controller.selectedGender.value == gender;
    return Expanded(
      child: InkWell(
        onTap: () => controller.selectedGender.value = gender,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xff004d4d) : const Color(0xffd7f3f5),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Center(
            child: Text(
              gender,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xff004d4d),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
