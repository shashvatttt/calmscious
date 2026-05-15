import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../view_model/doctor/doctor_slot_controller.dart';
import '../../res/components/back_btn.dart';

class DoctorSlotScreen extends StatefulWidget {
  const DoctorSlotScreen({super.key});

  @override
  State<DoctorSlotScreen> createState() => _DoctorSlotScreenState();
}

class _DoctorSlotScreenState extends State<DoctorSlotScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DoctorSlotController controller = Get.put(DoctorSlotController());
  String _selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f8f8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        shadowColor: Colors.black12,
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: BackBtn(),
        ),
        title: Text(
          "Slot Management",
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xff004d4d),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xff39d2d2),
          indicatorWeight: 3,
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 11),
          tabs: const [
            Tab(text: "SCHEDULE"),
            Tab(text: "OVERRIDES"),
            Tab(text: "TODAY'S SLOTS"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildScheduleTab(),
          _buildOverridesTab(),
          _buildTodayTab(),
        ],
      ),
      bottomNavigationBar: Obx(() => controller.isLoading.value
          ? const LinearProgressIndicator(
              color: Color(0xff39d2d2),
              backgroundColor: Color(0xffe0fafa),
            )
          : const SizedBox.shrink()),
    );
  }

  // ─────────────────────────── SCHEDULE TAB ───────────────────────────

  Widget _buildScheduleTab() {
    return Obx(() {
      if (controller.isLoading.value && controller.fixtures.isEmpty) {
        return const Center(child: CircularProgressIndicator(color: Color(0xff39d2d2)));
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: controller.fixtures.length,
        itemBuilder: (context, index) {
          final fixture = controller.fixtures[index];
          return _buildDayCard(fixture, index);
        },
      );
    });
  }

  Widget _buildDayCard(Map<String, dynamic> fixture, int index) {
    final dayName = controller.dayNames[fixture['dayOfWeek']];
    final isEnabled = fixture['isEnabled'] as bool;
    final slotDur = fixture['slotDuration'] ?? 30;
    final bufferT = fixture['bufferTime'] ?? 10;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isEnabled
              ? const Color(0xff39d2d2).withOpacity(0.4)
              : Colors.grey.shade100,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _dayBadge(dayName.substring(0, 3), isEnabled),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dayName,
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: isEnabled
                              ? const Color(0xff004d4d)
                              : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isEnabled
                            ? "${fixture['startTime']} – ${fixture['endTime']}  •  ${slotDur}min slots  •  ${bufferT}min buffer"
                            : "Not working",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: isEnabled
                              ? Colors.grey.shade600
                              : Colors.red.shade300,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isEnabled,
                  activeColor: const Color(0xff39d2d2),
                  onChanged: (val) {
                    final updated = Map<String, dynamic>.from(fixture);
                    updated['isEnabled'] = val;
                    controller.updateDayFixture(index, updated);
                  },
                ),
              ],
            ),
          ),
          // Edit row — only visible when enabled
          if (isEnabled) ...[
            Divider(height: 1, color: Colors.grey.shade100),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  _infoChip(Icons.access_time, "${fixture['startTime']}–${fixture['endTime']}"),
                  const SizedBox(width: 8),
                  _infoChip(Icons.timelapse_outlined, "$slotDur min"),
                  const SizedBox(width: 8),
                  _infoChip(Icons.pause_circle_outline, "$bufferT min buffer"),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _showEditFixtureSheet(index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xff004d4d).withOpacity(0.07),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.edit_outlined, size: 14, color: Color(0xff004d4d)),
                          const SizedBox(width: 5),
                          Text(
                            "Edit",
                            style: GoogleFonts.inter(
                              fontSize: 12,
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
            ),
          ],
        ],
      ),
    );
  }

  Widget _dayBadge(String label, bool active) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: active
            ? const Color(0xff39d2d2).withOpacity(0.12)
            : Colors.grey.shade100,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: active ? const Color(0xff004d4d) : Colors.grey,
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey.shade500),
        const SizedBox(width: 3),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  void _showEditFixtureSheet(int index) {
    final fixture = Map<String, dynamic>.from(controller.fixtures[index]);
    String startTime = fixture['startTime'];
    String endTime = fixture['endTime'];
    int slotDuration = fixture['slotDuration'] ?? 30;
    int bufferTime = fixture['bufferTime'] ?? 10;

    bool _isValidTimeRange(String start, String end) {
      final sParts = start.split(':');
      final eParts = end.split(':');
      final startMins = int.parse(sParts[0]) * 60 + int.parse(sParts[1]);
      final endMins = int.parse(eParts[0]) * 60 + int.parse(eParts[1]);
      return endMins > startMins;
    }

    Get.bottomSheet(
      StatefulBuilder(builder: (ctx, setModal) {
        final isValid = _isValidTimeRange(startTime, endTime);
        return Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Text(
                  "Set Working Hours",
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d),
                  ),
                ),
                Text(
                  controller.dayNames[fixture['dayOfWeek']],
                  style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 24),

                // Time pickers
                Row(
                  children: [
                    Expanded(
                      child: _timePickerTile("Start Time", startTime, (t) {
                        setModal(() => startTime = t);
                      }),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _timePickerTile("End Time", endTime, (t) {
                        setModal(() => endTime = t);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Validation warning
                if (!isValid)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.red.shade400, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'End time must be after start time. No slots will be generated otherwise.',
                            style: GoogleFonts.inter(fontSize: 12, color: Colors.red.shade700),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Slot Duration
                _buildInputRow(
                  icon: Icons.schedule,
                  label: "Session Duration",
                  sublabel: "How long each appointment lasts",
                  value: slotDuration,
                  unit: "min",
                  onChanged: (val) => setModal(() => slotDuration = val.clamp(1, 1440)), // min 1
                ),
                const SizedBox(height: 16),

                // Buffer Time
                _buildInputRow(
                  icon: Icons.hourglass_bottom_outlined,
                  label: "Buffer / Break Time",
                  sublabel: "Gap between sessions",
                  value: bufferTime,
                  unit: "min",
                  onChanged: (val) => setModal(() => bufferTime = val.clamp(0, 1440)),
                ),

                const SizedBox(height: 28),

                // Save
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isValid ? () {
                      final updated = {
                        ...fixture,
                        'startTime': startTime,
                        'endTime': endTime,
                        'slotDuration': slotDuration,
                        'bufferTime': bufferTime,
                        'isEnabled': true,
                      };
                      controller.updateDayFixture(index, updated);
                      Get.back();
                    } : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff004d4d),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "Save Changes",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      isScrollControlled: true,
    );
  }

  Widget _timePickerTile(String label, String value, Function(String) onPick) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: int.parse(value.split(':')[0]),
                minute: int.parse(value.split(':')[1]),
              ),
            );
            if (picked != null) {
              final fmt =
                  "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
              onPick(fmt);
            }
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xfff4f8f8),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 18, color: Color(0xff39d2d2)),
                const SizedBox(width: 10),
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: const Color(0xff004d4d),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputRow({
    required IconData icon,
    required String label,
    required String sublabel,
    required int value,
    required String unit,
    required Function(int) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xfff4f8f8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xff39d2d2).withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: const Color(0xff004d4d)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: const Color(0xff1e293b),
                  ),
                ),
                Text(
                  sublabel,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          // Input Field
          Row(
            children: [
              SizedBox(
                width: 70,
                height: 40,
                child: TextFormField(
                  initialValue: value.toString(),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: const Color(0xff004d4d),
                  ),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xff39d2d2)),
                    ),
                  ),
                  onChanged: (val) {
                    final intValue = int.tryParse(val);
                    if (intValue != null && intValue >= 0) {
                      onChanged(intValue);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Text(
                unit,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── OVERRIDES TAB ───────────────────────────

  Widget _buildOverridesTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: _addOverrideBanner(),
        ),
        Expanded(
          child: Obx(() {
            if (controller.overrides.isEmpty) {
              return _emptyOverrides();
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: controller.overrides.length,
              itemBuilder: (_, i) => _overrideCard(controller.overrides[i], i),
            );
          }),
        ),
      ],
    );
  }

  Widget _addOverrideBanner() {
    return GestureDetector(
      onTap: _showAddOverrideSheet,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xff004d4d), Color(0xff007a7a)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xff004d4d).withOpacity(0.3),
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
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.event_busy_outlined,
                  color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Add Override / Holiday",
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    "Block a full day or set partial availability",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.add_circle_outline,
                color: Color(0xff39d2d2), size: 28),
          ],
        ),
      ),
    );
  }

  Widget _emptyOverrides() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline,
              size: 60, color: Colors.green.shade200),
          const SizedBox(height: 16),
          Text(
            "No overrides set",
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "You are available as scheduled.",
            style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _overrideCard(Map<String, dynamic> override, int index) {
    final isFullDay = override['type'] == 'FULL_DAY_OFF';
    final timeRanges = override['timeRanges'] as List? ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFullDay ? Colors.red.shade100 : Colors.orange.shade100,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isFullDay
                  ? Colors.red.shade50
                  : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isFullDay ? Icons.block : Icons.access_time_filled,
              size: 20,
              color: isFullDay ? Colors.red.shade400 : Colors.orange.shade400,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  override['date'] ?? '',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: const Color(0xff004d4d),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isFullDay
                      ? "Full Day Off"
                      : "Partially Unavailable ${timeRanges.isNotEmpty ? '(${timeRanges.length} blocks)' : ''}",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: isFullDay ? Colors.red.shade400 : Colors.orange.shade600,
                  ),
                ),
                if (!isFullDay && timeRanges.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: timeRanges.map<Widget>((r) {
                      return Chip(
                        label: Text(
                          "${r['startTime']} – ${r['endTime']}",
                          style: GoogleFonts.inter(fontSize: 10),
                        ),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: Colors.orange.shade50,
                        side: BorderSide(color: Colors.orange.shade100),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.grey),
            onPressed: () {
              final id = override['_id'] ?? '';
              controller.removeOverride(id, index);
            },
          ),
        ],
      ),
    );
  }

  void _showAddOverrideSheet() {
    DateTime selectedDate = DateTime.now();
    String type = 'FULL_DAY_OFF';
    final List<Map<String, String>> partialTimeRanges = [];
    String partialStart = "09:00";
    String partialEnd = "11:00";

    Get.bottomSheet(
      StatefulBuilder(builder: (ctx, setModal) {
        return Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Text(
                  "Add Override",
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d),
                  ),
                ),
                const SizedBox(height: 20),

                // Date picker
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) setModal(() => selectedDate = date);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xfff4f8f8),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined,
                            color: Color(0xff39d2d2), size: 20),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('EEEE, MMM dd, yyyy').format(selectedDate),
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xff004d4d),
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Text(
                  "Override Type",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 10),

                // Type selection
                Row(
                  children: [
                    Expanded(
                      child: _overrideTypeBtn(
                        "Full Day Off",
                        Icons.block,
                        'FULL_DAY_OFF',
                        type,
                        Colors.red,
                        () => setModal(() => type = 'FULL_DAY_OFF'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _overrideTypeBtn(
                        "Partially Unavailable",
                        Icons.access_time_filled,
                        'PARTIAL_UNAVAILABLE',
                        type,
                        Colors.orange,
                        () => setModal(() => type = 'PARTIAL_UNAVAILABLE'),
                      ),
                    ),
                  ],
                ),

                // Partial time ranges
                if (type == 'PARTIAL_UNAVAILABLE') ...[
                  const SizedBox(height: 20),
                  Text(
                    "Unavailable Time Blocks",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Added ranges
                  ...partialTimeRanges.asMap().entries.map((e) {
                    final r = e.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.orange.shade100),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, size: 16, color: Colors.orange),
                          const SizedBox(width: 8),
                          Text(
                            "${r['startTime']} – ${r['endTime']}",
                            style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => setModal(() => partialTimeRanges.removeAt(e.key)),
                            child: const Icon(Icons.close, size: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }),

                  // Add new range row
                  Row(
                    children: [
                      Expanded(
                        child: _timePickerTile("Block From", partialStart, (t) {
                          setModal(() => partialStart = t);
                        }),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _timePickerTile("Block Until", partialEnd, (t) {
                          setModal(() => partialEnd = t);
                        }),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          setModal(() {
                            partialTimeRanges.add({
                              'startTime': partialStart,
                              'endTime': partialEnd,
                            });
                          });
                        },
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xff004d4d),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.add, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.addOverride(
                        date: DateFormat('yyyy-MM-dd').format(selectedDate),
                        type: type,
                        timeRanges: type == 'PARTIAL_UNAVAILABLE' ? partialTimeRanges : null,
                      );
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff004d4d),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      "Confirm Override",
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      isScrollControlled: true,
    );
  }

  Widget _overrideTypeBtn(
    String label,
    IconData icon,
    String value,
    String current,
    MaterialColor color,
    VoidCallback onTap,
  ) {
    final isSelected = current == value;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.shade50 : const Color(0xfff4f8f8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color.shade300 : Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color.shade400 : Colors.grey, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? color.shade700 : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────── TODAY'S SLOTS TAB ───────────────────────────

  Widget _buildTodayTab() {
    return Column(
      children: [
        // Date selector bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.parse(_selectedDate),
                          firstDate: DateTime.now().subtract(const Duration(days: 7)),
                          lastDate: DateTime.now().add(const Duration(days: 30)),
                        );
                        if (date != null) {
                          setState(() {
                            _selectedDate = DateFormat('yyyy-MM-dd').format(date);
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xfff4f8f8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                size: 18, color: Color(0xff39d2d2)),
                            const SizedBox(width: 10),
                            Text(
                              DateFormat('EEE, MMM dd').format(DateTime.parse(_selectedDate)),
                              style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xff004d4d)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      controller.fetchGeneratedSlots("me", _selectedDate);
                    },
                    icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
                    label: Text(
                      "Load Slots",
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff39d2d2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Legend
              Row(
                children: [
                  _legendDot(const Color(0xff39d2d2), "Available"),
                  const SizedBox(width: 16),
                  _legendDot(Colors.green, "Booked"),
                  const SizedBox(width: 16),
                  _legendDot(Colors.red.shade300, "Blocked"),
                ],
              ),
            ],
          ),
        ),
        // Grid
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.generatedSlots.isEmpty) {
              return const Center(child: CircularProgressIndicator(color: Color(0xff39d2d2)));
            }
            if (controller.generatedSlots.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.grid_view_outlined, size: 56, color: Colors.grey.shade300),
                    const SizedBox(height: 14),
                    Text("Tap 'Load Slots' to see today's schedule",
                        style: GoogleFonts.inter(color: Colors.grey)),
                  ],
                ),
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.0,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: controller.generatedSlots.length,
              itemBuilder: (_, i) {
                final slot = controller.generatedSlots[i];
                return _slotCell(slot);
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _slotCell(Map<String, dynamic> slot) {
    final isBooked = slot['isBooked'] == true;
    final isBlocked = slot['isManuallyBlocked'] == true || slot['isDisabled'] == true;
    final isPast = slot['isPast'] == true;

    Color bg, border, textColor;
    if (isPast) {
      bg = Colors.grey.shade100;
      border = Colors.grey.shade200;
      textColor = Colors.grey.shade400;
    } else if (isBooked) {
      bg = Colors.green.shade50;
      border = Colors.green.shade200;
      textColor = Colors.green.shade700;
    } else if (isBlocked) {
      bg = Colors.red.shade50;
      border = Colors.red.shade200;
      textColor = Colors.red.shade700;
    } else {
      bg = const Color(0xffe0fafa);
      border = const Color(0xff39d2d2);
      textColor = const Color(0xff004d4d);
    }

    return GestureDetector(
      onTap: isBooked || isPast
          ? null
          : () => controller.toggleManualBlock(
                date: _selectedDate,
                startTime: slot['startTime'],
                endTime: slot['endTime'],
                doctorId: "me",
              ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              slot['startTime'] ?? '',
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            if (isBooked)
              Icon(Icons.person_pin, size: 12, color: Colors.green.shade400),
            if (isBlocked && !isPast)
              Icon(Icons.lock_outline, size: 12, color: Colors.red.shade300),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade600)),
      ],
    );
  }
}
