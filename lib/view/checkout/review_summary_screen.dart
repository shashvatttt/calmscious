import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/checkout_controller.dart';

class ReviewSummaryScreen extends StatelessWidget {
  const ReviewSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CheckoutController>();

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
          "Review Summary",
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() => Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Card
                Row(
                  children: [
                    Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        image: DecorationImage(
                          image: NetworkImage(controller.itemInfo['image'] ?? 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=400'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.itemInfo['title'] ?? "Item",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xff0f172a),
                            ),
                          ),
                          Text(
                            controller.itemInfo['type'] ?? "Service",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: const Color(0xff64748b),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 35),
                
                // Detailed Information
                _buildInfoRow(controller.itemInfo['type'] == 'Consultation' ? "Doctor" : "Coach", controller.itemInfo['coach'] ?? "Expert"),
                const SizedBox(height: 20),
                _buildInfoRow("Duration", controller.itemInfo['duration'] ?? "N/A"),
                
                if (controller.itemInfo['date'] != null) ...[
                  const SizedBox(height: 20),
                  _buildInfoRow("Date", controller.itemInfo['date']),
                ],
                if (controller.itemInfo['time'] != null) ...[
                  const SizedBox(height: 20),
                  _buildInfoRow("Time", controller.itemInfo['time']),
                ],
                
                const SizedBox(height: 30),
                const Divider(color: Color(0xffe2e8f0)),
                const SizedBox(height: 30),
                
                // Price Breakdown
                _buildPriceRow("Amount", "₹${controller.grandTotal.value.toInt()}"),
                const SizedBox(height: 20),
                _buildPriceRow("Total", "₹${controller.grandTotal.value.toInt()}", isTotal: true),
                
                const SizedBox(height: 40),
                
                // Payment Method
                Text(
                  "Payment",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff0f172a),
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _getPaymentLogo(controller.selectedPaymentMethod.value),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.selectedPaymentMethod.value,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xff44474e),
                              ),
                            ),
                            Text(
                              "•••• •••• •••• 87562",
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: const Color(0xff94a3b8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => Get.back(),
                        child: Text(
                          "Change",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xff39d2d2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 120),
              ],
            ),
          ),
          
          // Continue Button
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: SizedBox(
              height: 60,
              child: ElevatedButton(
                onPressed: () => controller.completePayment(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff004d4d),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 8,
                  shadowColor: Colors.black45,
                ),
                child: Text(
                  "Continue",
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 15,
            color: const Color(0xff64748b),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: const Color(0xff0f172a),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: const Color(0xff64748b),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: isTotal ? 20 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: const Color(0xff0f172a),
          ),
        ),
      ],
    );
  }

  Widget _getPaymentLogo(String method) {
    String url = "https://img.icons8.com/color/48/000000/google-pay-india.png";
    if (method.contains("Paytm")) {
      url = "https://www.vectorlogo.zone/logos/paytm/paytm-ar21.png";
    }
    return Container(
      height: 35,
      width: 45,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: const Color(0xfff1f5f9)),
        image: DecorationImage(
          image: NetworkImage(url),
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
