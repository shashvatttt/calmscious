import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/cart_controller.dart';
import '../../res/routes/routes_name.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CartController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: const Color(0xfff8fafc),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xff0f172a), size: 20),
              onPressed: () => Get.back(),
            ),
            floating: true,
            expandedHeight: 120,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 15),
              title: Text(
                "Your Ritual",
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff0f172a),
                ),
              ),
            ),
          ),
          
          Obx(() {
            if (controller.cartItems.isEmpty) {
              return SliverFillRemaining(
                child: _buildEmptyState(),
              );
            }
            
            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = controller.cartItems[index];
                    return _buildPremiumCartItem(item, index, controller);
                  },
                  childCount: controller.cartItems.length,
                ),
              ),
            );
          }),
          
          // Spacing for fixed bottom bar
          const SliverToBoxAdapter(child: SizedBox(height: 250)),
        ],
      ),
      bottomSheet: Obx(() => controller.cartItems.isNotEmpty 
        ? _buildStickySummary(controller)
        : const SizedBox.shrink()),
    );
  }

  Widget _buildPremiumCartItem(item, int index, CartController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff004d4d).withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.network(
              item.image.isNotEmpty ? item.image : 'https://images.unsplash.com/photo-1602874801007-bd458cb6c975?q=80&w=400',
              height: 90,
              width: 90,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff0f172a)),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xff94a3b8)),
                      onPressed: () => controller.removeItem(index),
                    ),
                  ],
                ),
                Text(
                  "₹${item.price.toStringAsFixed(2)}",
                  style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xff004d4d)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildQtyAction(Icons.remove_rounded, () => controller.decrement(index)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Obx(() => Text("${item.quantity.value}", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold))),
                    ),
                    _buildQtyAction(Icons.add_rounded, () => controller.increment(index)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQtyAction(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xfff8fafc),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xfff1f5f9)),
        ),
        child: Icon(icon, size: 14, color: const Color(0xff0f172a)),
      ),
    );
  }

  Widget _buildStickySummary(CartController controller) {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 25, 25, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 40, offset: const Offset(0, -10)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSummaryLine("Order Subtotal", "₹${controller.subtotal.toStringAsFixed(2)}"),
          const SizedBox(height: 12),
          _buildSummaryLine("Taxes & Fees (8%)", "₹${controller.tax.toStringAsFixed(2)}"),
          const SizedBox(height: 12),
          _buildSummaryLine("Delivery Ritual", controller.shipping == 0 ? "Complimentary" : "₹${controller.shipping.toStringAsFixed(2)}", isHighlight: true),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(color: Color(0xfff1f5f9)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total Value", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff0f172a))),
              Text("₹${controller.total.toStringAsFixed(2)}", style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xff004d4d))),
            ],
          ),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: () => Get.toNamed(RouteName.checkoutShopScreen),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff0f172a),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Begin Checkout", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryLine(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xff64748b))),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14, 
            fontWeight: FontWeight.bold, 
            color: isHighlight ? const Color(0xff004d4d) : const Color(0xff0f172a),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(color: const Color(0xff004d4d).withOpacity(0.05), shape: BoxShape.circle),
            child: const Icon(Icons.shopping_basket_outlined, size: 50, color: Color(0xff004d4d)),
          ),
          const SizedBox(height: 25),
          Text("Empty Basket", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text("Add items to your mindful curation.", style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff64748b))),
          const SizedBox(height: 30),
          TextButton(
            onPressed: () => Get.back(),
            child: Text("Explore Gifts", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff004d4d))),
          ),
        ],
      ),
    );
  }
}



