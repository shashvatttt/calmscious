import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/library_controller.dart';

class MyBooksScreen extends StatelessWidget {
  const MyBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LibraryController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "My Books",
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.purchasedBooks.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          itemCount: controller.purchasedBooks.length,
          itemBuilder: (context, index) {
            final purchase = controller.purchasedBooks[index];
            // bookId might be a Map or an ID depending on API response
            final bookData = purchase.bookId;
            final String title = bookData is Map ? (bookData['title'] ?? 'Book') : 'Book Title';
            final String thumbnail = bookData is Map ? (bookData['thumbnail'] ?? '') : '';
            final String author = bookData is Map ? (bookData['author'] ?? 'Calmscious Press') : 'Author';
            final String bookId = bookData is Map ? (bookData['_id'] ?? '') : bookData.toString();

            return _buildLibraryCard(
              title: title,
              author: author,
              thumbnail: thumbnail,
              type: purchase.type,
              deliveryStatus: purchase.deliveryStatus,
              hasSoftcopyAccess: purchase.hasSoftcopyAccess,
              onDownload: () => controller.downloadBook(bookId),
            );
          },
        );
      }),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_books_outlined, size: 80, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 20),
          Text(
            "Your library is empty",
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xff94a3b8),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Explore our collection to start reading.",
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xff94a3b8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLibraryCard({
    required String title,
    required String author,
    required String thumbnail,
    required String type,
    required String deliveryStatus,
    required bool hasSoftcopyAccess,
    required VoidCallback onDownload,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xffe2e8f0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Book Thumbnail
          Container(
            width: 80,
            height: 110,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: NetworkImage(thumbnail.isNotEmpty ? thumbnail : "https://picsum.photos/200/300"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 15),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff0f172a),
                  ),
                ),
                Text(
                  "by $author",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xff64748b),
                  ),
                ),
                const SizedBox(height: 10),
                // Tags
                Row(
                  children: [
                    _buildTag(type, type == 'HARDCOPY' ? Colors.orange : Colors.blue),
                    const SizedBox(width: 8),
                    if (type == 'HARDCOPY')
                      _buildTag(deliveryStatus, _getDeliveryColor(deliveryStatus)),
                  ],
                ),
                const SizedBox(height: 15),
                // Action
                if (hasSoftcopyAccess)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onDownload,
                      icon: const Icon(Icons.download_rounded, size: 16, color: Colors.white),
                      label: const Text("Download PDF"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff004d4d),
                        foregroundColor: Colors.white,
                        textStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Color _getDeliveryColor(String status) {
    switch (status) {
      case 'DELIVERED': return Colors.green;
      case 'SHIPPED': return Colors.blue;
      default: return Colors.orange;
    }
  }
}
