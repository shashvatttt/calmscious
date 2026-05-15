import 'package:get/get.dart';
import 'cart_controller.dart';

class CourseDetailsController extends GetxController {
  final RxString bannerImage = "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=1904&auto=format&fit=crop".obs;
  final RxString title = "State of Mind".obs;
  final RxString instructor = "Shararat Kumari".obs;
  
  final RxString duration = "24 Hrs".obs;
  final RxString level = "Intermediate".obs;
  final RxString language = "English".obs;
  final RxDouble price = 0.0.obs;

  final CartController cartController = Get.find<CartController>();

  void addToCart() {
    cartController.addItem(
      CartItem(
        title: title.value,
        details: "Course • ${instructor.value}",
        image: bannerImage.value,
        price: price.value,
        type: "COURSE",
      ),
    );
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is Map) {
      final data = Get.arguments as Map<String, String>;
      title.value = data['title'] ?? title.value;
      duration.value = data['duration'] ?? duration.value;
      bannerImage.value = data['image'] ?? bannerImage.value;
      price.value = double.tryParse(data['adminPrice'] ?? '0') ?? 0.0;
      
      if (data['description'] != null && data['description']!.isNotEmpty) {
        overviewParagraphs.clear();
        overviewParagraphs.add(data['description']!);
      }
    }
  }

  final RxList<String> overviewParagraphs = <String>[
    "Embark on a transformative journey to align your mental clarity with your physical presence. Sarah Jenkins brings over 15 years of mindfulness expertise to help you navigate the complexities of the modern psyche.",
    "This course isn't just about meditation; it's a structural redesign of your daily habits. You'll learn the \"Quiet Echo\" technique, designed to reduce cortisol spikes and enhance cognitive focus through targeted somatic movement.",
  ].obs;

  final List<Map<String, dynamic>> includedItems = [
    {
      'title': '12 Breathwork Sessions',
      'subtitle': 'Focused oxygenation techniques',
      'icon': 'air',
      'isFullWidth': true,
    },
    {
      'title': 'Guided E-Journal',
      'subtitle': 'Daily reflection prompts',
      'icon': 'menu_book',
      'isFullWidth': false,
    },
    {
      'title': 'Community Access',
      'subtitle': 'Direct feedback rounds',
      'icon': 'groups',
      'isFullWidth': false,
    },
  ];
}
