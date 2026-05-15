import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/rate_gift_controller.dart';

class RateGiftScreen extends StatelessWidget {
  const RateGiftScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RateGiftController());
    final order = controller.order;

    if (order == null) {
      return const Scaffold(body: Center(child: Text("Invalid Order")));
    }

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff004d4d)),
          onPressed: () => controller.onBack(),
        ),
        title: Obx(() => Text(
          controller.hasReviewed.value ? "Your Review" : "Write a Review",
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        )),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Text(
              "Share Your Experience",
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xff004d4d),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Help others find their sanctuary by reviewing the items in your order.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xff44474e),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            
            // Product Selection (if multiple items)
            if (order.orderItems.length > 1) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "SELECT ITEM TO REVIEW",
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xff94a3b8)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: order.orderItems.length,
                  itemBuilder: (context, index) {
                    final item = order.orderItems[index];
                    return Obx(() {
                      final isSelected = controller.selectedProductId.value == item.productId;
                      return GestureDetector(
                        onTap: () => controller.selectProduct(item.productId),
                        child: Container(
                          width: 80,
                          margin: const EdgeInsets.only(right: 15),
                          decoration: BoxDecoration(
                            border: Border.all(color: isSelected ? const Color(0xff004d4d) : Colors.transparent, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              'https://images.unsplash.com/photo-1602874801007-bd458cb6c975?q=80&w=400', // Placeholder or use item image if available
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    });
                  },
                ),
              ),
              const SizedBox(height: 30),
            ],

            // Current selected item name
            // Current selected item name
            Obx(() {
              if (controller.isCheckingReview.value) {
                return const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Center(child: CircularProgressIndicator(color: Color(0xff004d4d))),
                );
              }

              final selectedItem = order.orderItems.firstWhere((element) => element.productId == controller.selectedProductId.value);
              return Column(
                children: [
                  Text(
                    selectedItem.nameSnapshot,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                  ),
                  if (controller.hasReviewed.value) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xff004d4d).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "Already Reviewed",
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                      ),
                    ),
                  ],
                ],
              );
            }),
            
            const SizedBox(height: 40),
            
            // Rating
            Text(
              "How would you rate it?",
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xff004d4d),
              ),
            ),
            const SizedBox(height: 20),
            Obx(() => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return GestureDetector(
                  onTap: () => controller.selectStars(index + 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Icon(
                      index < controller.selectedStars.value ? Icons.star : Icons.star_border,
                      size: 40,
                      color: const Color(0xff39d2d2),
                    ),
                  ),
                );
              }),
            )),
            
            const SizedBox(height: 40),
            
            // Comment
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Describe your experience",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff004d4d),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Obx(() => Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: controller.hasReviewed.value ? const Color(0xfff1f5f9) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: TextField(
                controller: controller.commentController,
                maxLines: 5,
                readOnly: controller.hasReviewed.value,
                decoration: InputDecoration.collapsed(
                  hintText: "What did you love? How was the quality? Any feedback for others?",
                  hintStyle: GoogleFonts.inter(fontSize: 12, color: const Color(0xff94a3b8), height: 1.5),
                ),
              ),
            )),
            
            const SizedBox(height: 50),
            
            Obx(() {
              if (controller.isCheckingReview.value || controller.hasReviewed.value) {
                return const SizedBox.shrink();
              }
              return SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: controller.isLoading.value ? null : () => controller.submitReview(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff004d4d),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: controller.isLoading.value 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Submit Review",
                            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.send_outlined, color: Colors.white, size: 18),
                        ],
                      ),
                ),
              );
            }),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
