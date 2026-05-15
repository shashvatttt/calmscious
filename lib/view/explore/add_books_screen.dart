import 'package:calmscious/data/models/book_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/add_books_controller.dart';
import '../../view_model/main_controller.dart';
import '../main/main_screen.dart';

class AddBooksScreen extends StatelessWidget {
  const AddBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<MainController>()) {
      Get.put(MainController());
    }
    final controller = Get.put(AddBooksController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Add Books",
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => controller.skip(),
            child: Text(
              "Skip",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xff94a3b8),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Stack(
        children: [
          Obx(() => controller.isLoading.value 
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                itemCount: controller.books.length,
                itemBuilder: (context, index) {
                  final book = controller.books[index];
                  return _buildBookCard(book, controller);
                },
              ),
          ),
          
          // Floating Cart Bar
          Obx(() {
            if (controller.itemCount == 0) return const SizedBox.shrink();
            return Positioned(
              bottom: 100, // Adjusted for common navbar
              left: 20,
              right: 20,
              child: Container(
                height: 70,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xff004d4d),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "${controller.itemCount} Items Selected",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "₹${controller.totalAmount.toStringAsFixed(2)} TOTAL",
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => controller.viewCart(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "View Cart",
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xff004d4d),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
      
      bottomNavigationBar: MainScreen().customBottomNavigationBar,
    );
  }

  Widget _buildBookCard(BookModel book, AddBooksController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 480,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              image: DecorationImage(
                image: NetworkImage(book.thumbnail ?? "https://picsum.photos/400/250?random=12"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff0f172a),
                    ),
                  ),
                  Text(
                    "by ${book.author ?? 'Calmscious Press'}",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xff64748b),
                    ),
                  ),
                ],
              ),
              Text(
                "From ₹${(book.softcopyPrice > 0 ? book.softcopyPrice : book.hardcopyPrice).toStringAsFixed(0)}",
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff004d4d),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ...List.generate(5, (index) {
                return Icon(
                  Icons.star,
                  size: 14,
                  color: const Color(0xff004d4d),
                );
              }),
              const SizedBox(width: 8),
              Text(
                "(124)",
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: const Color(0xff94a3b8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton(
              onPressed: () => controller.openFormatSelection(book),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff004d4d),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                "Add to Cart",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
