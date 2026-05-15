import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/journal_controller.dart';
import '../../res/components/back_btn.dart';

class AddJournalScreen extends StatefulWidget {
  const AddJournalScreen({super.key});

  @override
  State<AddJournalScreen> createState() => _AddJournalScreenState();
}

class _AddJournalScreenState extends State<AddJournalScreen> {
  final TextEditingController _contentController = TextEditingController();
  final RxInt _selectedMood = 5.obs;
  final RxString _selectedPrivacy = 'private'.obs;

  final List<Map<String, dynamic>> _moods = [
    {'label': 'Awful', 'emoji': '😞', 'value': 2},
    {'label': 'Sad', 'emoji': '😟', 'value': 4},
    {'label': 'Neutral', 'emoji': '😐', 'value': 6},
    {'label': 'Good', 'emoji': '😊', 'value': 8},
    {'label': 'Amazing', 'emoji': '🤩', 'value': 10},
  ];

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<JournalController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: BackBtn(),
        ),
        title: Text('New Reflection', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Obx(() => TextButton(
            onPressed: controller.isLoading.value ? null : () async {
              if (_contentController.text.trim().isEmpty) {
                Get.snackbar('Empty Content', 'Please write something before saving.');
                return;
              }
              final success = await controller.addJournal(
                _contentController.text.trim(),
                _selectedMood.value,
                _selectedPrivacy.value,
              );
              if (success) {
                Get.back();
                Get.snackbar('Success', 'Reflection saved to your diary.');
              }
            },
            child: controller.isLoading.value 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text('Save', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xff39d2d2))),
          )),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How are you feeling?',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff1e293b)),
            ),
            const SizedBox(height: 15),
            _buildMoodSelector(),
            const SizedBox(height: 30),
            Text(
              "What's on your mind?",
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff1e293b)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _contentController,
              maxLines: 10,
              minLines: 5,
              decoration: InputDecoration(
                hintText: 'Start writing...',
                hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
                filled: true,
                fillColor: const Color(0xfff8fafc),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(20),
              ),
              style: GoogleFonts.inter(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 30),
            _buildPrivacyToggle(),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: _moods.map((mood) {
        return Obx(() {
          final isSelected = _selectedMood.value == mood['value'];
          return GestureDetector(
            onTap: () => _selectedMood.value = mood['value'],
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xff39d2d2).withOpacity(0.1) : const Color(0xfff8fafc),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? const Color(0xff39d2d2) : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Text(mood['emoji'], style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(height: 8),
                Text(
                  mood['label'],
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? const Color(0xff39d2d2) : const Color(0xff64748b),
                  ),
                ),
              ],
            ),
          );
        });
      }).toList(),
    );
  }

  Widget _buildPrivacyToggle() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.security_rounded, color: Color(0xff64748b)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Privacy Settings',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      'Choose who can see this entry',
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Obx(() => Row(
            children: [
              _buildPrivacyOption('private', 'Private', Icons.lock_outline),
              const SizedBox(width: 10),
              _buildPrivacyOption('shared', 'Share with Therapist', Icons.people_outline),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildPrivacyOption(String value, String label, IconData icon) {
    final isSelected = _selectedPrivacy.value == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => _selectedPrivacy.value = value,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xff39d2d2) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? const Color(0xff39d2d2) : const Color(0xffe2e8f0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : const Color(0xff64748b)),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xff64748b),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
