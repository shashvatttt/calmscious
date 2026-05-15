import 'package:get/get.dart';

class CoachDetailsController extends GetxController {
  final RxString searchQuery = ''.obs;

  final List<Map<String, dynamic>> coaches = [
    {
      'name': 'Dr. Elena Vance',
      'experience': '12 years',
      'category': 'Holistic Psychologist',
      'rating': 4.9,
      'image': 'https://images.unsplash.com/photo-1594824476967-48c8b964273f?q=80&w=1887&auto=format&fit=crop',
    },
    {
      'name': 'Marcus Aurelius',
      'experience': '8 years',
      'category': 'Mindfulness Coach',
      'rating': 4.8,
      'image': 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=1887&auto=format&fit=crop',
    },
    {
      'name': 'Sarah Jenkins',
      'experience': '6 years',
      'category': 'Yoga Specialist',
      'rating': 4.7,
      'image': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=1888&auto=format&fit=crop',
    },
  ];

  void onSearchChanged(String query) {
    searchQuery.value = query;
  }
}
