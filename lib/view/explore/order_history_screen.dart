import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../view_model/shop_order_history_controller.dart';
import '../../res/routes/routes_name.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShopOrderHistoryController());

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
              onPressed: () => controller.onBack(),
            ),
            floating: true,
            centerTitle: true,
            title: Text(
              "Your Journey",
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff0f172a)),
            ),
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _buildPremiumFilterTab("ACTIVE", controller),
                    _buildPremiumFilterTab("COMPLETED", controller),
                    _buildPremiumFilterTab("CANCELLED", controller),
                  ],
                ),
              ),
            ),
          ),
          
          Obx(() {
            if (controller.isLoading.value) {
              return const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: Color(0xff004d4d))),
              );
            }

            if (controller.orders.isEmpty) {
              return SliverFillRemaining(
                child: _buildEmptyOrdersState(),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final order = controller.orders[index];
                    return _buildPremiumOrderCard(order, controller);
                  },
                  childCount: controller.orders.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPremiumFilterTab(String type, ShopOrderHistoryController controller) {
    return Obx(() {
      final isSelected = controller.selectedType.value == type;
      return GestureDetector(
        onTap: () => controller.changeType(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xff004d4d) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected 
              ? [BoxShadow(color: const Color(0xff004d4d).withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))]
              : [],
            border: Border.all(color: isSelected ? Colors.transparent : const Color(0xffe2e8f0)),
          ),
          child: Text(
            type,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : const Color(0xff64748b),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildPremiumOrderCard(dynamic order, ShopOrderHistoryController controller) {
    final formattedDate = DateFormat('MMM d, yyyy').format(order.createdAt);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "ID: ${order.readableOrderId}",
                style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xff0f172a)),
              ),
              _buildStatusBadge(order.orderStatus),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            formattedDate,
            style: GoogleFonts.inter(fontSize: 11, color: const Color(0xff94a3b8)),
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider(color: Color(0xfff1f5f9))),
          
          ...order.orderItems.map<Widget>((item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 4, height: 4,
                  decoration: const BoxDecoration(color: Color(0xff004d4d), shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "${item.quantity}x ${item.nameSnapshot}",
                    style: GoogleFonts.inter(fontSize: 13, color: const Color(0xff475569)),
                  ),
                ),
                Text(
                  "₹${(item.priceSnapshot * item.quantity).toStringAsFixed(2)}",
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xff0f172a)),
                ),
              ],
            ),
          )).toList(),
          
          const Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider(color: Color(0xfff1f5f9))),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("VALUE", style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: const Color(0xff94a3b8), letterSpacing: 0.5)),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text("₹${order.totalAmount.toStringAsFixed(2)}", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xff004d4d))),
                      const SizedBox(width: 8),
                      Text("(Incl. ₹${order.tax.toStringAsFixed(2)} tax)", style: GoogleFonts.inter(fontSize: 10, color: const Color(0xff64748b))),
                    ],
                  ),
                ],
              ),
              _buildOrderActions(order, controller),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderActions(dynamic order, ShopOrderHistoryController controller) {
    if (order.orderStatus == 'PENDING') {
      return TextButton(
        onPressed: () => _showCancelDialog(order.id, controller),
        child: Text("Cancel", style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.red)),
      );
    }
    
    if (order.orderStatus == 'DELIVERED') {
      return Row(
        children: [
          IconButton(
            onPressed: () => Get.toNamed(RouteName.rateGiftScreen, arguments: order),
            icon: const Icon(Icons.star_outline_rounded, size: 20, color: Color(0xff004d4d)),
          ),
          const SizedBox(width: 5),
          ElevatedButton(
            onPressed: () => Get.toNamed(RouteName.returnGiftScreen, arguments: order),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff0f172a),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Text("Service", style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      );
    }
    
    return const SizedBox.shrink();
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'DELIVERED':   color = Colors.green;        break;
      case 'CANCELLED':   color = Colors.red;           break;
      case 'SHIPPED':     color = Colors.blue;          break;
      case 'PROCESSING':  color = Colors.orange;        break;
      case 'PENDING':     color = Colors.amber.shade700; break;
      default:            color = Colors.grey;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Widget _buildEmptyOrdersState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(color: const Color(0xff004d4d).withOpacity(0.05), shape: BoxShape.circle),
            child: const Icon(Icons.history_rounded, size: 50, color: Color(0xff004d4d)),
          ),
          const SizedBox(height: 25),
          Text("No History Yet", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text("Your mindful rituals will appear here.", style: GoogleFonts.inter(fontSize: 14, color: const Color(0xff64748b))),
          const SizedBox(height: 30),
          TextButton(
            onPressed: () => Get.back(),
            child: Text("Explore Now", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff004d4d))),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(String orderId, ShopOrderHistoryController controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Cancel Ritual", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to cancel this order?", style: GoogleFonts.inter()),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text("No", style: GoogleFonts.inter(color: const Color(0xff64748b)))),
          TextButton(
            onPressed: () {
              Get.back();
              controller.cancelOrder(orderId);
            },
            child: Text("Yes, Cancel", style: GoogleFonts.inter(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
