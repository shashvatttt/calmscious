import 'package:get/get.dart';
import '../../data/models/ecommerce_models.dart';
import '../../data/network/api_provider.dart';

class ProductReviewsController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final RxList<Review> reviews = <Review>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxString productId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      productId.value = Get.arguments;
      fetchReviews();
    }
  }

  Future<void> fetchReviews({int? page}) async {
    if (productId.value.isEmpty) return;

    try {
      isLoading.value = true;
      final response = await apiProvider.getProductReviews(
        productId.value,
        page: page ?? currentPage.value,
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (data is List) {
          reviews.value = data.map((e) => Review.fromJson(e)).toList();
        } else if (data is Map) {
          reviews.value = (data['data'] as List).map((e) => Review.fromJson(e)).toList();
          currentPage.value = data['page'] ?? 1;
          totalPages.value = data['totalPages'] ?? 1;
        }
      }
    } catch (e) {
      print("Error fetching reviews: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markHelpful(String reviewId) async {
    try {
      final response = await apiProvider.markReviewHelpful(reviewId);
      if (response.statusCode == 200) {
        fetchReviews();
      }
    } catch (e) {
      print("Error marking review as helpful: $e");
    }
  }

  void onBack() {
    Get.back();
  }
}
