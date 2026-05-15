import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/music_controller.dart';
import '../../res/components/back_btn.dart';
import '../../data/models/music_model.dart';
import 'package:audioplayers/audioplayers.dart';

class VibrationalArchiveScreen extends StatelessWidget {
  const VibrationalArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MusicController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          // Background Gradient
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xff39d2d2).withOpacity(0.1),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xff39d2d2)));
                    }
                    if (controller.musicList.isEmpty) {
                      return _buildEmptyState();
                    }
                    return _buildMusicList(controller);
                  }),
                ),
              ],
            ),
          ),
          
          // Now Playing Bar
          Obx(() => controller.currentPlaying.value != null 
            ? _buildMiniPlayer(controller) 
            : const SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BackBtn(),
              const SizedBox(width: 15),
              Text(
                'Vibrational Archive',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff1e293b),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Frequencies to heal your mind & soul',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xff64748b),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMusicList(MusicController controller) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: controller.musicList.length,
      itemBuilder: (context, index) {
        final music = controller.musicList[index];
        return _buildMusicCard(music, controller);
      },
    );
  }

  Widget _buildMusicCard(MusicModel music, MusicController controller) {
    return Obx(() {
      final isPlaying = controller.currentPlaying.value?.id == music.id && 
                       controller.playerState.value == PlayerState.playing;
      
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              image: music.thumbnail != null 
                ? DecorationImage(image: NetworkImage(music.thumbnail!), fit: BoxFit.cover)
                : null,
              color: const Color(0xff39d2d2).withOpacity(0.1),
            ),
            child: music.thumbnail == null 
              ? const Icon(Icons.music_note_rounded, color: Color(0xff39d2d2))
              : null,
          ),
          title: Text(
            music.title,
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: const Color(0xff1e293b),
            ),
          ),
          subtitle: Text(
            music.artist ?? 'Nature Sounds',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xff64748b),
            ),
          ),
          trailing: GestureDetector(
            onTap: () => controller.playMusic(music),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isPlaying ? const Color(0xff39d2d2) : const Color(0xfff1f5f9),
              ),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: isPlaying ? Colors.white : const Color(0xff39d2d2),
                size: 24,
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildMiniPlayer(MusicController controller) {
    final music = controller.currentPlaying.value!;
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: music.thumbnail != null ? NetworkImage(music.thumbnail!) : null,
                      backgroundColor: Colors.white24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            music.title,
                            style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            music.artist ?? 'Artist',
                            style: GoogleFonts.inter(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        controller.playerState.value == PlayerState.playing 
                          ? Icons.pause_rounded 
                          : Icons.play_arrow_rounded,
                        color: Colors.white),
                      onPressed: () => controller.playMusic(music),
                    ),
                    IconButton(
                      icon: const Icon(Icons.stop_rounded, color: Colors.white),
                      onPressed: () => controller.stopMusic(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Obx(() => LinearProgressIndicator(
                  value: controller.duration.value.inMilliseconds > 0 
                    ? controller.position.value.inMilliseconds / controller.duration.value.inMilliseconds 
                    : 0,
                  backgroundColor: Colors.white10,
                  valueColor: const AlwaysStoppedAnimation(Color(0xff39d2d2)),
                  minHeight: 2,
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.music_off_outlined, size: 60, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'No frequencies found',
            style: GoogleFonts.inter(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
