import 'package:get/get.dart';
import '../../data/models/ecommerce_models.dart';
import '../../data/network/api_provider.dart';
import 'cart_controller.dart';

class ProductDetailsController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final CartController cartController = Get.find<CartController>();

  final Rxn<Product> product = Rxn<Product>();
  final RxBool isLoading = false.obs;
  final RxInt selectedVariantIndex = 0.obs;
  final RxInt selectedImageIndex = 0.obs;

  // Review Aggregates
  final RxDouble avgRating = 0.0.obs;
  final RxInt totalReviews = 0.obs;
  final RxMap<String, int> ratingDistribution = <String, int>{}.obs;
  final RxList<ProductReview> reviews = <ProductReview>[].obs;
  final RxBool isLoadingReviews = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      fetchProductDetails(Get.arguments);
    }
  }

  Future<void> fetchProductDetails(String id) async {
    try {
      isLoading.value = true;
      final response = await apiProvider.getProductDetails(id);
      if (response.statusCode == 200) {
        product.value = Product.fromJson(response.data['data']);
        _fetchProductReviews(id);
      }
    } catch (e) {
      print("Error fetching product details: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchProductReviews(String id) async {
    try {
      isLoadingReviews.value = true;
      final response = await apiProvider.getProductReviews(id);
      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (data != null) {
          avgRating.value = (data['avgRating'] as num?)?.toDouble() ?? 0.0;
          totalReviews.value = data['totalReviews'] as int? ?? 0;
          
          if (data['distribution'] != null) {
            final dist = data['distribution'] as Map<String, dynamic>;
            ratingDistribution.value = dist.map((key, value) => MapEntry(key, value as int));
          }

          if (data['reviews'] != null) {
            reviews.value = (data['reviews'] as List)
                .map((e) => ProductReview.fromJson(e))
                .toList();
          }
        }
      }
    } catch (e) {
      print("Error fetching reviews: $e");
    } finally {
      isLoadingReviews.value = false;
    }
  }

  void selectVariant(int index) {
    selectedVariantIndex.value = index;
  }

  void onImageChanged(int index) {
    selectedImageIndex.value = index;
  }

  void addToCart() {
    if (product.value != null) {
      final variant = product.value!.variants.isNotEmpty
          ? product.value!.variants[selectedVariantIndex.value]
          : null;
      
      if (variant != null && variant.stock <= 0) {
        Get.snackbar("Out of Stock", "This variant is currently unavailable");
        return;
      }

      cartController.addItem(product.value!, variant);
    }
  }

  double get currentPrice {
    if (product.value == null) return 0;
    if (product.value!.variants.isEmpty) return product.value!.price;
    return product.value!.variants[selectedVariantIndex.value].price;
  }
}
