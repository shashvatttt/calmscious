import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/product_reviews_controller.dart';

class ProductReviewsScreen extends StatelessWidget {
  const ProductReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductReviewsController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff004d4d)),
          onPressed: () => controller.onBack(),
        ),
        title: Text(
          "Gift Reviews",
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.reviews.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xff004d4d)));
        }

        if (controller.reviews.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star_border, size: 60, color: Colors.grey[300]),
                const SizedBox(height: 10),
                const Text("No reviews yet for this product."),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Simple summary
              Text(
                "Community Feedback",
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff64748b),
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 30),
              
              // Reviews List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.reviews.length,
                itemBuilder: (context, index) {
                  final review = controller.reviews[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: const Color(0xffd1f5f9),
                              backgroundImage: review.buyerAvatar != null ? NetworkImage(review.buyerAvatar!) : null,
                              child: review.buyerAvatar == null ? const Icon(Icons.person, color: Color(0xff004d4d)) : null,
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    review.buyerName,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xff004d4d),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.verified, color: Color(0xff004d4d), size: 12),
                                      const SizedBox(width: 4),
                                      Text(
                                        "VERIFIED BUYER",
                                        style: GoogleFonts.inter(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xff64748b),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: List.generate(5, (starIdx) {
                                return Icon(
                                  starIdx < review.rating ? Icons.star : Icons.star_border,
                                  color: const Color(0xff004d4d),
                                  size: 14,
                                );
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          review.comment,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: const Color(0xff44474e),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => controller.markHelpful(review.id),
                              child: Row(
                                children: [
                                  const Icon(Icons.thumb_up_outlined, color: Color(0xff004d4d), size: 16),
                                  const SizedBox(width: 5),
                                  Text(
                                    "Helpful (${review.helpfulCount})",
                                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              
              if (controller.currentPage.value < controller.totalPages.value)
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: ElevatedButton(
                    onPressed: () => controller.fetchReviews(page: controller.currentPage.value + 1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffd1f5f9),
                      foregroundColor: const Color(0xff004d4d),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                    child: const Text("Load More Reviews"),
                  ),
                ),
              const SizedBox(height: 40),
            ],
          ),
        );
      }),
    );
  }
}
