import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../res/routes/routes_name.dart';
import '../../view_model/shop_controller.dart';
import '../widgets/cart_sticky_bar.dart';

class ExploreView extends StatelessWidget {
  const ExploreView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShopController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      body: Stack(
        children: [
          // Background soft gradient blobs
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xff004d4d).withOpacity(0.05),
              ),
            ),
          ),
          
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                floating: true,
                pinned: true,
                backgroundColor: const Color(0xfff8fafc).withOpacity(0.8),
                elevation: 0,
                expandedHeight: 120,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 20, bottom: 15),
                  title: Text(
                    "Gift Curations",
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff0f172a),
                    ),
                  ),
                ),
                actions: [
                  _buildHeaderAction(Icons.history, () => Get.toNamed(RouteName.orderHistoryScreen)),
                  _buildHeaderAction(Icons.shopping_cart_outlined, () => Get.toNamed(RouteName.cartShopScreen), isCart: true),
                  const SizedBox(width: 15),
                ],
              ),
              
              // Search & Filters
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: Column(
                    children: [
                      // Premium Search
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xff004d4d).withOpacity(0.04),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: TextField(
                          onChanged: (value) => controller.search(value),
                          decoration: InputDecoration(
                            hintText: "Find your frequency...",
                            hintStyle: GoogleFonts.inter(fontSize: 14, color: const Color(0xff94a3b8)),
                            border: InputBorder.none,
                            icon: const Icon(Icons.search_rounded, color: Color(0xff004d4d), size: 22),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      
                      // Categories
                      Obx(() => controller.isLoadingCategories.value
                        ? _buildCategorySkeleton()
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            child: Row(
                              children: [
                                _buildCategoryChip(
                                  "All Gifts",
                                  isSelected: controller.selectedCategoryId.value.isEmpty,
                                  onTap: () => controller.selectCategory(''),
                                ),
                                ...controller.categories.map((cat) => _buildCategoryChip(
                                  cat.name,
                                  isSelected: controller.selectedCategoryId.value == cat.id,
                                  onTap: () => controller.selectCategory(cat.id),
                                )),
                              ],
                            ),
                          ),
                      ),
                    ],
                  ),
                ),
              ),

              // Product Grid/List
              Obx(() {
                if (controller.isLoadingProducts.value && controller.products.isEmpty) {
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildProductSkeleton(),
                        childCount: 3,
                      ),
                    ),
                  );
                }

                if (controller.products.isEmpty) {
                  return SliverFillRemaining(
                    child: _buildEmptyState(),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = controller.products[index];
                        return _buildPremiumProductCard(product);
                      },
                      childCount: controller.products.length,
                    ),
                  ),
                );
              }),

              
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),

          // View Cart sticky bar — slides in when cart has items
          const CartStickyBar(bottomOffset: 20),
        ],
      ),
    );
  }

  Widget _buildHeaderAction(IconData icon, VoidCallback onTap, {bool isCart = false}) {
    return Container(
      margin: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: const Color(0xff0f172a), size: 22),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildPremiumProductCard(product) {
    return GestureDetector(
      onTap: () => Get.toNamed(RouteName.productDetailsScreen, arguments: product.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xff004d4d).withOpacity(0.06),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'product_${product.id}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                    child: Image.network(
                      product.images.isNotEmpty ? product.images[0] : 'https://images.unsplash.com/photo-1602874801007-bd458cb6c975?q=80&w=400',
                      height: 240,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 240,
                        color: const Color(0xfff1f5f9),
                        child: const Icon(Icons.image_not_supported, color: Color(0xff94a3b8)),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite_border, color: Color(0xff004d4d), size: 20),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xff0f172a),
                          ),
                        ),
                      ),
                      Text(
                        "₹${product.price.toInt()}",
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xff004d4d),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xff64748b),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildMiniBadge(Icons.local_shipping_outlined, "Free Shipping", const Color(0xff004d4d)),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_rounded, color: Color(0xff004d4d)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, {bool isSelected = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xff004d4d) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected ? [
            BoxShadow(
              color: const Color(0xff004d4d).withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 6),
            )
          ] : [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xff64748b),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySkeleton() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(4, (index) => Container(
          width: 100,
          height: 45,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
        )),
      ),
    );
  }

  Widget _buildProductSkeleton() {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      height: 350,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xff004d4d).withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shopping_bag_outlined, size: 50, color: Color(0xff004d4d)),
          ),
          const SizedBox(height: 25),
          Text(
            "Nothing found",
            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xff0f172a)),
          ),
          const SizedBox(height: 10),
          Text(
            "Try a different frequency or check back later.",
            style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff64748b)),
          ),
        ],
      ),
    );
  }
}
