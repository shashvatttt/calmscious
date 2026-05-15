import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../data/models/ecommerce_models.dart';
import '../../view_model/shop_receipt_controller.dart';

class EReceiptScreen extends StatelessWidget {
  const EReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShopReceiptController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        backgroundColor: const Color(0xfff8fafc),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Color(0xff004d4d), size: 30),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "E-Receipt",
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xff004d4d)));
        }
        if (controller.error.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.receipt_long_outlined, size: 60, color: Color(0xff94a3b8)),
                  const SizedBox(height: 20),
                  Text(
                    controller.error.value,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 15, color: const Color(0xff64748b)),
                  ),
                ],
              ),
            ),
          );
        }
        final EReceipt receipt = controller.receipt.value!;
        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
              child: Column(
                children: [
                  // ── Header Card ──
                  _buildHeaderCard(receipt),
                  const SizedBox(height: 16),

                  // ── Items Card ──
                  _buildSectionCard(
                    title: "Items Ordered",
                    icon: Icons.shopping_bag_outlined,
                    child: Column(
                      children: receipt.items.map((item) => _buildItemRow(item)).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Pricing Summary Card ──
                  _buildSectionCard(
                    title: "Payment Summary",
                    icon: Icons.receipt_outlined,
                    child: Column(
                      children: [
                        _buildPriceLine("Subtotal", "₹${receipt.summary.subtotal.toStringAsFixed(2)}"),
                        if (receipt.summary.shipping > 0)
                          _buildPriceLine("Shipping", "₹${receipt.summary.shipping.toStringAsFixed(2)}"),
                        if (receipt.summary.shipping == 0)
                          _buildPriceLine("Shipping", "Complimentary", valueColor: const Color(0xff004d4d)),
                        _buildPriceLine("Taxes & Fees", "₹${receipt.summary.tax.toStringAsFixed(2)}"),
                        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Color(0xfff1f5f9))),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Total Paid", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xff0f172a))),
                            Text("₹${receipt.summary.total.toStringAsFixed(2)}", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xff004d4d))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Delivery Address Card ──
                  _buildSectionCard(
                    title: "Delivery Address",
                    icon: Icons.location_on_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(receipt.buyer.name, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xff0f172a))),
                        const SizedBox(height: 4),
                        Text(receipt.buyer.address.fullAddress, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xff64748b), height: 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Payment Method Card ──
                  _buildSectionCard(
                    title: "Payment Details",
                    icon: Icons.payment_outlined,
                    child: Column(
                      children: [
                        _buildInfoRow("Method", receipt.payment.method),
                        const SizedBox(height: 10),
                        _buildInfoRow("Order ID", receipt.payment.orderId),
                        const SizedBox(height: 10),
                        _buildInfoRow(
                          "Status",
                          receipt.payment.status,
                          valueColor: receipt.payment.status == 'PAID' ? Colors.green.shade600 : const Color(0xffef4444),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Save PDF Button ──
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: SizedBox(
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: () => Get.snackbar(
                    "Coming Soon",
                    "PDF download will be available soon.",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: const Color(0xff004d4d),
                    colorText: Colors.white,
                    margin: const EdgeInsets.all(20),
                    borderRadius: 15,
                  ),
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: Text("Save as PDF", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff004d4d),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 4,
                    shadowColor: const Color(0xff004d4d).withOpacity(0.3),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeaderCard(EReceipt receipt) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff004d4d), Color(0xff006666)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 16),
          Text("Order Confirmed", style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 6),
          Text(receipt.orderNumber, style: GoogleFonts.inter(fontSize: 14, color: Colors.white70, letterSpacing: 1.0)),
          const SizedBox(height: 4),
          Text(
            DateFormat("dd MMM yyyy, hh:mm a").format(receipt.date.toLocal()),
            style: GoogleFonts.inter(fontSize: 12, color: Colors.white54),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text("Receipt: ${receipt.receiptId}", style: GoogleFonts.inter(fontSize: 11, color: Colors.white70, letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xff004d4d)),
              const SizedBox(width: 8),
              Text(title, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xff0f172a), letterSpacing: 0.3)),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildItemRow(EReceiptItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 6, height: 6,
            decoration: const BoxDecoration(color: Color(0xff004d4d), shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xff0f172a))),
                Text("Qty: ${item.quantity}  ×  ₹${item.price.toStringAsFixed(2)}", style: GoogleFonts.inter(fontSize: 11, color: const Color(0xff94a3b8))),
              ],
            ),
          ),
          Text("₹${item.total.toStringAsFixed(2)}", style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xff0f172a))),
        ],
      ),
    );
  }

  Widget _buildPriceLine(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xff64748b))),
          Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: valueColor ?? const Color(0xff0f172a))),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xff64748b))),
        Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: valueColor ?? const Color(0xff0f172a))),
      ],
    );
  }
}
