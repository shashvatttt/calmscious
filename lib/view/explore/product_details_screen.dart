import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/product_details_controller.dart';
import '../../data/models/ecommerce_models.dart';
import '../../res/routes/routes_name.dart';
import '../widgets/cart_sticky_bar.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductDetailsController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      extendBody: true,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xff004d4d)));
        }

        final product = controller.product.value;
        if (product == null) {
          return const Center(child: Text("Product not found"));
        }

        return Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverHeader(product, controller),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(25.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainInfo(product, controller),
                        const SizedBox(height: 35),
                        if (product.story.isNotEmpty) _buildStorySection(product),
                        _buildFeaturesGrid(product),
                        const SizedBox(height: 35),
                        _buildDescription(product),
                        const SizedBox(height: 35),
                        if (product.variants.isNotEmpty) _buildVariantSelector(product, controller),
                        const SizedBox(height: 35),
                        _buildReviewsSection(controller),
                        const SizedBox(height: 150), // Spacing for floating bar + sticky cart
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            // Glassmorphic Floating Bottom Bar
            _buildFloatingBottomBar(product, controller),

            // View Cart sticky bar (slides in when cart has items)
            const CartStickyBar(bottomOffset: 110),

            // Custom Back Button
            Positioned(
              top: 50,
              left: 20,
              child: _buildCircularAction(Icons.arrow_back_ios_new, () => Get.back()),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSliverHeader(Product product, ProductDetailsController controller) {
    return SliverAppBar(
      expandedHeight: 450,
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            PageView.builder(
              itemCount: product.images.length,
              onPageChanged: controller.onImageChanged,
              itemBuilder: (context, index) {
                return Hero(
                  tag: 'product_${product.id}',
                  child: Image.network(
                    product.images[index],
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  product.images.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: controller.selectedImageIndex.value == index ? 24 : 8,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircularAction(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Icon(icon, color: const Color(0xff0f172a), size: 18),
      ),
    );
  }

  Widget _buildMainInfo(Product product, ProductDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xff004d4d).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                product.brand.toUpperCase(),
                style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xff004d4d), letterSpacing: 1),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                const Icon(Icons.star_rounded, color: Color(0xfff59e0b), size: 18),
                const SizedBox(width: 4),
                Obx(() => Text(
                  controller.totalReviews.value > 0
                      ? "${controller.avgRating.value.toStringAsFixed(1)} (${controller.totalReviews.value} reviews)"
                      : "No reviews yet",
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xff475569)),
                )),
              ],
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          product.name,
          style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: const Color(0xff0f172a), height: 1.1),
        ),
      ],
    );
  }

  Widget _buildStorySection(Product product) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xfff1f5f9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Color(0xff004d4d), size: 20),
              const SizedBox(width: 10),
              Text("The Intention", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff0f172a))),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            product.story,
            style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff475569), height: 1.6, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesGrid(Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 35),
        Text("EXPERIENCE", style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xff94a3b8), letterSpacing: 1)),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
          childAspectRatio: 2.5,
          children: product.features.map((f) => _buildFeatureCard(f)).toList(),
        ),
      ],
    );
  }

  Widget _buildFeatureCard(ProductFeature feature) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xfff1f5f9)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(_getIconData(feature.icon), color: const Color(0xff004d4d), size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              feature.label,
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xff1e293b)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription(Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("COMPOSITION", style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xff94a3b8), letterSpacing: 1)),
        const SizedBox(height: 15),
        Text(
          product.description,
          style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff475569), height: 1.6),
        ),
      ],
    );
  }

  Widget _buildVariantSelector(Product product, ProductDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("SELECT ${product.variants[0].type.toUpperCase()}", style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xff94a3b8), letterSpacing: 1)),
        const SizedBox(height: 15),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(
            product.variants.length,
            (index) => _buildVariantChip(index, product.variants[index], controller),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingBottomBar(Product product, ProductDetailsController controller) {
    return Positioned(
      bottom: 30,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xff0f172a).withOpacity(0.95),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(color: const Color(0xff0f172a).withOpacity(0.2), blurRadius: 30, offset: const Offset(0, 10)),
          ],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Total Investment", style: GoogleFonts.inter(fontSize: 10, color: Colors.white.withOpacity(0.6))),
                Text(
                  "₹${controller.currentPrice.toInt()}",
                  style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(width: 30),
            Expanded(
              child: ElevatedButton(
                onPressed: () => controller.addToCart(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff004d4d),
                  foregroundColor: Colors.white,
                  fixedSize: const Size.fromHeight(55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: Text("Enhance Ritual", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(ProductFeature feature) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: Icon(_getIconData(feature.icon), color: const Color(0xff004d4d), size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          feature.label.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 8,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'diamond': return Icons.diamond_outlined;
      case 'water': return Icons.water_drop_outlined;
      case 'warranty': return Icons.verified_outlined;
      default: return Icons.star_outline;
    }
  }

  Widget _buildVariantChip(int index, ProductVariant variant, ProductDetailsController controller) {
    final isSelected = controller.selectedVariantIndex.value == index;
    final isOutOfStock = variant.stock <= 0;

    return GestureDetector(
      onTap: isOutOfStock ? null : () => controller.selectVariant(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xff004d4d) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xffe2e8f0),
            width: 1.5,
          ),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xff004d4d).withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))] : null,
        ),
        child: Column(
          children: [
            Text(
              variant.name,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xff1e293b),
              ),
            ),
            if (isOutOfStock)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  "OUT OF STOCK",
                  style: GoogleFonts.inter(fontSize: 8, color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsSection(ProductDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("REVIEWS & RATINGS", style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xff94a3b8), letterSpacing: 1)),
        const SizedBox(height: 15),
        
        Obx(() {
          if (controller.isLoadingReviews.value) {
            return const Center(child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(color: Color(0xff004d4d)),
            ));
          }

          if (controller.totalReviews.value == 0) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xfff1f5f9))),
              child: Center(
                child: Text("No reviews yet. Be the first to share your experience!", style: GoogleFonts.inter(color: const Color(0xff64748b), fontSize: 13)),
              ),
            );
          }

          return Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xfff1f5f9)),
            ),
            child: Column(
              children: [
                // Header (4.6 / 5)
                Row(
                  children: [
                    Text(
                      controller.avgRating.value.toStringAsFixed(1),
                      style: GoogleFonts.outfit(fontSize: 48, fontWeight: FontWeight.bold, color: const Color(0xff0f172a), height: 1.0),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < controller.avgRating.value.round() ? Icons.star_rounded : Icons.star_outline_rounded,
                              color: const Color(0xfff59e0b),
                              size: 20,
                            );
                          }),
                        ),
                        const SizedBox(height: 4),
                        Text("Based on ${controller.totalReviews.value} reviews", style: GoogleFonts.inter(fontSize: 12, color: const Color(0xff64748b))),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                
                // Distribution Bars
                ...List.generate(5, (index) {
                  final starLabel = (5 - index).toString();
                  final count = controller.ratingDistribution[starLabel] ?? 0;
                  final percentage = controller.totalReviews.value > 0 ? (count / controller.totalReviews.value) : 0.0;
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Text("$starLabel", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xff475569))),
                        const SizedBox(width: 5),
                        const Icon(Icons.star_rounded, color: Color(0xfff59e0b), size: 14),
                        const SizedBox(width: 15),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: percentage,
                              backgroundColor: const Color(0xfff1f5f9),
                              color: const Color(0xff004d4d),
                              minHeight: 8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        SizedBox(
                          width: 30,
                          child: Text(count.toString(), style: GoogleFonts.inter(fontSize: 12, color: const Color(0xff64748b)), textAlign: TextAlign.right),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 30),
                const Divider(color: Color(0xfff1f5f9)),
                const SizedBox(height: 15),

                // Review List
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: controller.reviews.length,
                  separatorBuilder: (context, index) => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 15),
                    child: Divider(color: Color(0xfff1f5f9)),
                  ),
                  itemBuilder: (context, index) {
                    final review = controller.reviews[index];
                    return _buildReviewItem(review);
                  },
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildReviewItem(ProductReview review) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xff004d4d).withOpacity(0.1),
              backgroundImage: review.buyerAvatar != null ? NetworkImage(review.buyerAvatar!) : null,
              child: review.buyerAvatar == null 
                  ? Text(review.buyerName.isNotEmpty ? review.buyerName[0].toUpperCase() : '?', style: GoogleFonts.outfit(color: const Color(0xff004d4d), fontWeight: FontWeight.bold))
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(review.buyerName, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xff0f172a))),
                  Text("${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}", style: GoogleFonts.inter(fontSize: 10, color: const Color(0xff94a3b8))),
                ],
              ),
            ),
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  index < review.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: const Color(0xfff59e0b),
                  size: 14,
                );
              }),
            ),
          ],
        ),
        if (review.comment.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(review.comment, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xff475569), height: 1.5)),
        ],
      ],
    );
  }
}

