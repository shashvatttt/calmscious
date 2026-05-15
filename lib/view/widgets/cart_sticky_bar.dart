import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/cart_controller.dart';
import '../../res/routes/routes_name.dart';

/// Swiggy-style floating "View Cart" bar.
/// Shows only when the cart has ≥ 1 item.
/// Place inside a Stack's Positioned or as a bottomSheet alternative.
class CartStickyBar extends StatelessWidget {
  /// Offset from the bottom (default 100 so it sits above any existing bottom bar).
  final double bottomOffset;

  const CartStickyBar({super.key, this.bottomOffset = 100});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return Obx(() {
      final itemCount = cart.cartItems.fold<int>(0, (sum, i) => sum + i.quantity.value);
      final total = cart.total;

      if (itemCount == 0) return const SizedBox.shrink();

      return Positioned(
        bottom: bottomOffset,
        left: 16,
        right: 16,
        child: AnimatedSlide(
          offset: itemCount > 0 ? Offset.zero : const Offset(0, 1),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: itemCount > 0 ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: GestureDetector(
              onTap: () => Get.toNamed(RouteName.cartShopScreen),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xff004d4d), Color(0xff006868)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xff004d4d).withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Item count badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "$itemCount item${itemCount > 1 ? 's' : ''}",
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const Spacer(),

                    // View Cart label + icon
                    Row(
                      children: [
                        Text(
                          "View Cart",
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 13),
                      ],
                    ),

                    const Spacer(),

                    // Total price
                    Text(
                      "₹${total.toStringAsFixed(2)}",
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
