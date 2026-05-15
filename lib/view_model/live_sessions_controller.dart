import 'package:get/get.dart';

class LiveSessionModel {
  final String title;
  final String image;
  final String viewers;

  LiveSessionModel({
    required this.title,
    required this.image,
    required this.viewers,
  });
}

class LiveSessionsController extends GetxController {
  final List<LiveSessionModel> liveSessions = [
    LiveSessionModel(
      title: "Meditate With Sarah",
      image: "https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=400",
      viewers: "4.1k",
    ),
    LiveSessionModel(
      title: "Healing Techniques",
      image: "https://images.unsplash.com/photo-1499209974431-9dac3adaf471?q=80&w=400",
      viewers: "4.1k",
    ),
    LiveSessionModel(
      title: "Morning Routine",
      image: "https://images.unsplash.com/photo-1545208393-21602d13b52b?q=80&w=400",
      viewers: "2.8k",
    ),
    LiveSessionModel(
      title: "Sound Bath",
      image: "https://images.unsplash.com/photo-1528715471579-d1bcf0ba5e83?q=80&w=400",
      viewers: "1.5k",
    ),
  ];

  void onBack() {
    Get.back();
  }
}
