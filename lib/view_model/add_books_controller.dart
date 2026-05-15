import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import '../data/models/book_model.dart';
import '../../data/network/api_provider.dart';
import '../../res/routes/routes_name.dart';
import '../view/explore/components/format_selection_dialog.dart';
import 'cart_controller.dart';

class AddBooksController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();
  final CartController cartController = Get.put(CartController());

  final RxList<BookModel> books = <BookModel>[].obs;
  final RxBool isLoading = true.obs;

  // Cart logic specific to books
  int get itemCount => cartController.cartItems.length;
  double get totalAmount => cartController.total;

  @override
  void onInit() {
    super.onInit();
    fetchBooks();
  }

  void fetchBooks() async {
    isLoading.value = true;
    try {
      final dio.Response response = await apiProvider.getBooks();
      if (response.statusCode == 200 && response.data['data'] != null) {
        final List<dynamic> data = response.data['data'];
        books.value = data.map((item) => BookModel.fromJson(item)).toList();
      } else {
        Get.snackbar("Error", "Failed to fetch books");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong while fetching books");
    } finally {
      isLoading.value = false;
    }
  }

  void skip() {
    Get.offAllNamed(RouteName.homeScreen);
  }

  void viewCart() {
    Get.toNamed(RouteName.cartShopScreen);
  }

  void openFormatSelection(BookModel book) {
    Get.dialog(
      FormatSelectionDialog(
        book: book,
        onConfirm: (format, price) {
          cartController.addItem(
            CartItem(
              title: book.title,
              details: "Format: $format",
              image: book.thumbnail ?? "https://picsum.photos/200/300",
              price: price,
              bookId: book.id,
              type: format.toUpperCase(),
            ),
          );
          Get.back(); // Close dialog
          Get.snackbar(
            "Added to Cart",
            "${book.title} ($format) added successfully",
            snackPosition: SnackPosition.BOTTOM,
          );
        },
      ),
    );
  }
}
