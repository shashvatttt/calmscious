import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../view_model/book_session_controller.dart';
import '../main/main_screen.dart';

class BookSessionScreen extends StatelessWidget {
  const BookSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BookSessionController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left,
              color: Color(0xff004d4d), size: 30),
          onPressed: () => controller.onBack(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text(
              "Pick a Date",
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xff064e3b),
              ),
            ),
            const SizedBox(height: 6),
            Obx(() {
              if (controller.dates.isEmpty) return const SizedBox.shrink();
              final idx = controller.selectedDateIndex.value;
              if (idx >= controller.dates.length) return const SizedBox.shrink();
              return Text(
                DateFormat('MMMM yyyy')
                    .format(controller.dates[idx].dateTime),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff64748b),
                ),
              );
            }),
            const SizedBox(height: 16),

            // ── Date strip (Obx tracks selectedDateIndex) ──
            SizedBox(
              height: 100,
              child: Obx(() {
                final currentIdx = controller.selectedDateIndex.value;
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.dates.length,
                  itemBuilder: (_, i) {
                    final d = controller.dates[i];
                    final selected = currentIdx == i;
                    return _DateChip(
                      key: ValueKey('date_$i'),
                      day: d.day,
                      date: d.date,
                      isSelected: selected,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.selectDate(i);
                      },
                    );
                  },
                );
              }),
            ),

            const SizedBox(height: 32),

            Row(
              children: [
                Text(
                  "Select Time",
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff064e3b),
                  ),
                ),
                const Spacer(),
                Obx(() {
                  final cnt = controller.availableSlots
                      .where((s) => !s.isBooked && !s.isDisabled)
                      .length;
                  if (cnt == 0) return const SizedBox.shrink();
                  return _Pill('$cnt slots');
                }),
              ],
            ),
            const SizedBox(height: 16),

            // ── Time grid (Obx tracks selectedTimeIndex + slot list) ──
            Obx(() {
              if (controller.isLoadingSlots.value) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(
                        color: Color(0xff004d4d)),
                  ),
                );
              }

              if (controller.errorMessage.value.isNotEmpty) {
                return Center(
                  child: Text(controller.errorMessage.value,
                      style: GoogleFonts.inter(color: Colors.red)),
                );
              }

              if (controller.availableSlots.isEmpty) {
                return _EmptySlots();
              }

              final slots = controller.availableSlots;
              final bool capped = slots.length > 60;
              final displaySlots = capped ? slots.take(60).toList() : slots;
              final currentSelectedTimeIdx = controller.selectedTimeIndex.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (capped)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xfffffbeb),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xfffde68a)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, size: 16, color: Color(0xffd97706)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Showing first 60 of ${slots.length} slots. Doctor should increase session duration.',
                              style: GoogleFonts.inter(fontSize: 12, color: const Color(0xffb45309)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.0,
                    ),
                    itemCount: displaySlots.length,
                    itemBuilder: (_, i) {
                      final slot = displaySlots[i];
                      final selected = currentSelectedTimeIdx == i;
                      final disabled = slot.isBooked || slot.isDisabled;

                      return _SlotChip(
                        key: ValueKey('slot_$i'),
                        time: slot.startTime,
                        isSelected: selected,
                        isBooked: slot.isBooked,
                        isDisabled: disabled,
                        onTap: disabled
                            ? null
                            : () {
                                HapticFeedback.selectionClick();
                                controller.selectTime(i);
                              },
                      );
                    },
                  ),
                ],
              );
            }),

            const SizedBox(height: 32),

            // ── Summary card ──
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xffd1fae5).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.calendar_today_outlined,
                        color: Color(0xff004d4d), size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Session Summary",
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xff004d4d),
                            )),
                        const SizedBox(height: 4),
                        Obx(() => Text(
                              controller.summaryText,
                              style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xff44474e),
                                  height: 1.5),
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── CTA ──
            SizedBox(
              width: double.infinity,
              height: 62,
              child: Obx(() => ElevatedButton(
                    onPressed: controller.isBooking.value
                        ? null
                        : () => controller.onConfirmAppointment(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff004d4d),
                      disabledBackgroundColor:
                          const Color(0xff004d4d).withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 4,
                    ),
                    child: controller.isBooking.value
                        ? const CircularProgressIndicator(
                            color: Colors.white)
                        : Text(
                            "Confirm & Pay — ₹${controller.sessionPrice.value.toInt()}",
                            style: GoogleFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  )),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: MainScreen().customBottomNavigationBar,
    );
  }
}

// ─────────────────────────────────────────────
// Date Chip
// ─────────────────────────────────────────────
class _DateChip extends StatelessWidget {
  final String day;
  final String date;
  final bool isSelected;
  final VoidCallback onTap;

  const _DateChip({
    super.key,
    required this.day,
    required this.date,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeInOut,
        width: 68,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xff004d4d) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xff39d2d2)
                : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xff004d4d).withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.7)
                    : const Color(0xff94a3b8),
              ),
              child: Text(day),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xff0f172a),
              ),
              child: Text(date),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.only(top: 5),
              width: isSelected ? 18 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: const Color(0xff39d2d2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Slot Chip
// ─────────────────────────────────────────────
class _SlotChip extends StatelessWidget {
  final String time;
  final bool isSelected;
  final bool isBooked;
  final bool isDisabled;
  final VoidCallback? onTap;

  const _SlotChip({
    super.key,
    required this.time,
    required this.isSelected,
    required this.isBooked,
    required this.isDisabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white
              : isDisabled
                  ? Colors.grey.shade100
                  : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Colors.blue
                : isBooked
                    ? Colors.red.shade200
                    : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.6)
                          : isDisabled
                              ? Colors.grey.shade400
                              : const Color(0xff94a3b8),
                    ),
                    const SizedBox(width: 4),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.4,
                        color: isSelected
                            ? Colors.blue.shade700
                            : isBooked
                                ? Colors.red.shade300
                                : const Color(0xff94a3b8),
                      ),
                      child: Text(isBooked ? 'BOOKED' : 'AVAILABLE'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: GoogleFonts.outfit(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? Colors.blue
                        : isDisabled
                            ? Colors.grey.shade400
                            : const Color(0xff004d4d),
                  ),
                  child: Text(time),
                ),
              ],
            ),
            // ✔ badge
            if (isSelected)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check,
                      size: 11, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────
class _Pill extends StatelessWidget {
  final String label;
  const _Pill(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xff39d2d2).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: const Color(0xff004d4d),
        ),
      ),
    );
  }
}

class _EmptySlots extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: Color(0xfff1f5f9),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.event_busy_outlined,
                size: 40, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 16),
          Text(
            "No slots available",
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xff475569),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "The doctor is not scheduled for this day\nor all slots are booked.\nTry a different date.",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xff94a3b8),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
