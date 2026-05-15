import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../view_model/journal_controller.dart';
import '../../res/routes/routes_name.dart';
import '../../data/models/journal_model.dart';
import 'package:intl/intl.dart';

class JournalDashboardScreen extends StatelessWidget {
  const JournalDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(JournalController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('Mindfulness Diary', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.journals.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xff39d2d2)));
        }

        return RefreshIndicator(
          onRefresh: controller.fetchData,
          color: const Color(0xff39d2d2),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStreakWidget(controller),
                const SizedBox(height: 25),
                _buildMoodChart(controller),
                const SizedBox(height: 30),
                _buildLogsHeader(),
                const SizedBox(height: 15),
                _buildLogsList(controller),
                const SizedBox(height: 100), // Space for FAB
              ],
            ),
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(RouteName.addJournalScreen),
        backgroundColor: const Color(0xff39d2d2),
        label: Text('New Entry', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white)),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildStreakWidget(JournalController controller) {
    final streak = controller.streak.value?.currentStreak ?? 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff39d2d2), Color(0xff2ab1b1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff39d2d2).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$streak Day Streak!',
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Keep it up! Your mind thanks you.',
                  style: GoogleFonts.inter(fontSize: 13, color: Colors.white.withOpacity(0.9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodChart(JournalController controller) {
    final trendData = controller.moodTrendData;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mood Over Time',
          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff1e293b)),
        ),
        const SizedBox(height: 15),
        Container(
          height: 180,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
          ),
          child: trendData.isEmpty 
          ? const Center(child: Text('Not enough data to show mood trend'))
          : LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: trendData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
                    isCurved: true,
                    color: const Color(0xff39d2d2),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xff39d2d2).withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
        ),
      ],
    );
  }

  Widget _buildLogsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Entries',
          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff1e293b)),
        ),
        TextButton(
          onPressed: () {},
          child: Text('See All', style: GoogleFonts.inter(color: const Color(0xff39d2d2), fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildLogsList(JournalController controller) {
    if (controller.journals.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(Icons.notes_rounded, size: 50, color: Colors.grey.withOpacity(0.3)),
            const SizedBox(height: 10),
            Text('No entries yet. Start writing today!', style: GoogleFonts.inter(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.journals.length,
      itemBuilder: (context, index) {
        final journal = controller.journals[index];
        return _buildJournalCard(journal);
      },
    );
  }

  Widget _buildJournalCard(JournalModel journal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xfff1f5f9)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: CircleAvatar(
          backgroundColor: _getMoodColor(journal.mood).withOpacity(0.1),
          child: Text(_getMoodEmoji(journal.mood), style: const TextStyle(fontSize: 20)),
        ),
        title: Text(
          journal.content,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xff1e293b)),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            journal.createdAt != null ? DateFormat('MMM dd, yyyy • hh:mm a').format(journal.createdAt!) : 'Just now',
            style: GoogleFonts.inter(fontSize: 11, color: const Color(0xff94a3b8)),
          ),
        ),
      ),
    );
  }

  Color _getMoodColor(int mood) {
    if (mood >= 8) return Colors.green;
    if (mood >= 6) return Colors.lime;
    if (mood >= 4) return Colors.orange;
    return Colors.red;
  }

  String _getMoodEmoji(int mood) {
    if (mood >= 8) return '😊';
    if (mood >= 6) return '🙂';
    if (mood >= 4) return '😐';
    return '😞';
  }
}
