import 'package:get/get.dart';
import '../../data/models/ecommerce_models.dart';
import '../../data/network/api_provider.dart';

class ShopController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final RxList<Category> categories = <Category>[].obs;
  final RxList<Product> products = <Product>[].obs;
  final RxBool isLoadingCategories = false.obs;
  final RxBool isLoadingProducts = false.obs;
  final RxString selectedCategoryId = ''.obs;
  final RxString selectedGender = 'ALL'.obs;
  final RxString searchController = ''.obs;
  
  Worker? _searchWorker;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
    fetchProducts();
    
    // Premium debouncer for search
    _searchWorker = debounce(searchController, (query) {
      fetchProducts(search: query as String);
    }, time: const Duration(milliseconds: 600));
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    super.onClose();
  }

  Future<void> fetchCategories() async {
    try {
      isLoadingCategories.value = true;
      final response = await apiProvider.getCategories();
      if (response.statusCode == 200) {
        categories.value = (response.data['data'] as List)
            .map((e) => Category.fromJson(e))
            .toList();
      }
    } catch (e) {
      print("Error fetching categories: $e");
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<void> fetchProducts({String? categoryId, String? search, String? gender}) async {
    try {
      isLoadingProducts.value = true;
      final response = await apiProvider.getProducts(
        categoryId: categoryId ?? (selectedCategoryId.value.isEmpty ? null : selectedCategoryId.value),
        search: search ?? (searchController.value.isEmpty ? null : searchController.value),
        gender: gender ?? (selectedGender.value == 'ALL' ? null : selectedGender.value),
      );
      if (response.statusCode == 200) {
        products.value = (response.data['data']['products'] as List)
            .map((e) => Product.fromJson(e))
            .toList();
      }
    } catch (e) {
      print("Error fetching products: $e");
    } finally {
      isLoadingProducts.value = false;
    }
  }

  void selectCategory(String id) {
    if (selectedCategoryId.value == id) {
      selectedCategoryId.value = '';
    } else {
      selectedCategoryId.value = id;
    }
    fetchProducts();
  }

  void selectGender(String gender) {
    selectedGender.value = gender;
    fetchProducts();
  }

  void search(String query) {
    searchController.value = query;
    // Debouncer handles the fetch
  }
}
