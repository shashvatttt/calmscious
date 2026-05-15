import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  // Selected feeling/mood
  final RxInt selectedMoodIndex = 0.obs;

  final List<Map<String, dynamic>> moods = [
    {'label': 'Happy', 'emoji': Icons.sentiment_satisfied_alt_rounded},
    {'label': 'Calm', 'emoji': Icons.sentiment_neutral_rounded},
    {'label': 'Crying', 'emoji': Icons.sentiment_very_dissatisfied_rounded},
    {'label': 'Angry', 'emoji': Icons.sentiment_very_dissatisfied_outlined},
    {'label': 'Anxious', 'emoji': Icons.sentiment_dissatisfied_rounded},
  ];

  void selectMood(int index) {
    selectedMoodIndex.value = index;
  }

  // Placeholder data for sessions and music
  final List<Map<String, String>> popularSessions = [
    {
      'title': 'Sit With Yourself',
      'subtitle': 'A gentle introduction to stillness',
      'image': 'https://picsum.photos/250/150?random=1'
    },
    {
      'title': 'One Breath at a Time',
      'subtitle': 'Finding focus through breathing',
      'image': 'https://picsum.photos/250/150?random=2'
    },
  ];

  final List<Map<String, String>> liveSessions = [
    {
      'title': 'Sit With Yourself',
      'subtitle': 'A gentle introduction to stillness',
      'image': 'https://picsum.photos/250/150?random=3',
      'isLive': 'true'
    },
    {
      'title': 'Evening Reflection',
      'subtitle': 'Finding focus through breathing',
      'image': 'https://picsum.photos/250/150?random=4',
      'isLive': 'false'
    },
  ];

  final List<Map<String, String>> calmingMusic = [
    {
      'title': 'Sound Of OM',
      'details': 'AMBIENT • 60M',
      'image': 'https://picsum.photos/150/150?random=5'
    },
    {
      'title': 'Flowing Water',
      'details': 'NATURE • 45M',
      'image': 'https://picsum.photos/150/150?random=6'
    },
  ];
}
