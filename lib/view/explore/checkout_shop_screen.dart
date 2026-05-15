import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/checkout_shop_controller.dart';

class CheckoutShopScreen extends StatelessWidget {
  const CheckoutShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CheckoutShopController());

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xff0f172a), size: 20),
          onPressed: () => controller.onBack(),
        ),
        centerTitle: true,
        title: Text(
          "Secure Checkout",
          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xff0f172a)),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _buildProgressSteps(),
            const SizedBox(height: 30),
            
            _buildSectionHeader("SHIPPING DESTINATION"),
            const SizedBox(height: 15),
            _buildAddressCard(controller),
            
            const SizedBox(height: 35),
            _buildSectionHeader("SHIPPING RITUAL"),
            const SizedBox(height: 15),
            _buildShippingSelector(controller),
            
            const SizedBox(height: 35),
            _buildSectionHeader("ORDER CURATION"),
            const SizedBox(height: 15),
            _buildItemsList(controller),
            
            const SizedBox(height: 35),
            _buildSectionHeader("VALUE SUMMARY"),
            const SizedBox(height: 15),
            _buildValueSummaryCard(controller),
            
            const SizedBox(height: 120),
          ],
        ),
      ),
      bottomSheet: _buildPayButton(controller),
    );
  }

  Widget _buildProgressSteps() {
    return Row(
      children: [
        _buildStepIndicator("Cart", true),
        _buildStepLine(true),
        _buildStepIndicator("Details", true),
        _buildStepLine(false),
        _buildStepIndicator("Order", false),
      ],
    );
  }

  Widget _buildStepIndicator(String label, bool isDone) {
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isDone ? const Color(0xff004d4d) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xff004d4d), width: 2),
          ),
          child: isDone ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
        ),
        const SizedBox(height: 8),
        Text(label, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: isDone ? const Color(0xff004d4d) : const Color(0xff94a3b8))),
      ],
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 20),
        color: isActive ? const Color(0xff004d4d) : const Color(0xffe2e8f0),
      ),
    );
  }

  Widget _buildAddressCard(CheckoutShopController controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: const Color(0xff004d4d).withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xff004d4d).withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
            child: const Icon(Icons.location_on_rounded, color: Color(0xff004d4d), size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(controller.addressType.value, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("${controller.street.value}, ${controller.city.value}\n${controller.state.value}, ${controller.pincode.value}", style: GoogleFonts.inter(fontSize: 12, color: const Color(0xff64748b), height: 1.4)),
              ],
            )),
          ),
          TextButton(
            onPressed: () => controller.editAddress(),
            child: Text("Change", style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xff004d4d))),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(CheckoutShopController controller) {
    return Obx(() => Column(
      children: controller.cartController.cartItems.map((item) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(item.image, height: 50, width: 50, fit: BoxFit.cover),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600)),
                  Text("Qty: ${item.quantity.value}", style: GoogleFonts.inter(fontSize: 11, color: const Color(0xff64748b))),
                ],
              ),
            ),
            Text("₹${(item.price * item.quantity.value).toStringAsFixed(2)}", style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      )).toList(),
    ));
  }

  Widget _buildValueSummaryCard(CheckoutShopController controller) {
    return Obx(() => Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xff0f172a),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: const Color(0xff0f172a).withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          _buildSummaryLine("Order Subtotal", "₹${controller.subtotal.toStringAsFixed(2)}", Colors.white70),
          const SizedBox(height: 12),
          _buildSummaryLine("Taxes & Fees (8%)", "₹${controller.tax.toStringAsFixed(2)}", Colors.white70),
          const SizedBox(height: 12),
          _buildSummaryLine("Delivery Ritual", controller.shipping == 0 ? "Complimentary" : "₹${controller.shipping.toStringAsFixed(2)}", Colors.white70),
          const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider(color: Colors.white10)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total Commitment", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              Text("₹${controller.total.toStringAsFixed(2)}", style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ],
      ),
    ));
  }

  Widget _buildSummaryLine(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 13, color: color)),
        Text(value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }

  Widget _buildPayButton(CheckoutShopController controller) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      color: const Color(0xfff8fafc),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton(
          onPressed: () => controller.processPayment(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff004d4d),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security_rounded, size: 18),
              const SizedBox(width: 10),
              Text("Confirm Order", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
  }

  Widget _buildShippingSelector(CheckoutShopController controller) {
    return Row(
      children: [
        Expanded(child: _buildShippingOption(controller, "Standard", "3-5 Business Days", "Complimentary")),
        const SizedBox(width: 15),
        Expanded(child: _buildShippingOption(controller, "Express", "1-2 Business Days", "₹250")),
      ],
    );
  }

  Widget _buildShippingOption(CheckoutShopController controller, String method, String time, String price) {
    return Obx(() {
      final isSelected = controller.selectedShippingMethod.value == method;
      return GestureDetector(
        onTap: () => controller.selectShippingMethod(method),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xff004d4d) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? const Color(0xff004d4d) : const Color(0xffe2e8f0), width: 2),
            boxShadow: isSelected ? [BoxShadow(color: const Color(0xff004d4d).withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))] : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(method == "Standard" ? Icons.local_shipping_outlined : Icons.bolt_rounded, size: 20, color: isSelected ? Colors.white : const Color(0xff004d4d)),
                  if (isSelected) const Icon(Icons.check_circle, size: 16, color: Colors.white),
                ],
              ),
              const SizedBox(height: 12),
              Text(method, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : const Color(0xff0f172a))),
              Text(time, style: GoogleFonts.inter(fontSize: 10, color: isSelected ? Colors.white70 : const Color(0xff64748b))),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: const Color(0xff64748b),
        letterSpacing: 1.2,
      ),
    );
  }
