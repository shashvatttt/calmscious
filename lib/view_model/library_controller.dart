import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import '../data/models/purchase_model.dart';
import '../../data/network/api_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class LibraryController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  final RxList<PurchaseModel> purchasedBooks = <PurchaseModel>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchLibrary();
  }

  Future<void> fetchLibrary() async {
    isLoading.value = true;
    try {
      final dio.Response response = await apiProvider.getMyBooks();
      if (response.statusCode == 200 && response.data['data'] != null) {
        final List<dynamic> data = response.data['data'];
        purchasedBooks.value = data.map((item) => PurchaseModel.fromJson(item)).toList();
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch your library");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> downloadBook(String bookId) async {
    try {
      final dio.Response response = await apiProvider.getBookDownloadUrl(bookId);
      if (response.statusCode == 200 && response.data['data'] != null) {
        final String url = response.data['data']['url'];
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          Get.snackbar("Error", "Could not open download link");
        }
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to generate download link");
    }
  }
}
