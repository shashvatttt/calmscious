import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../view_model/checkout_controller.dart';

class PaymentMethodScreen extends StatelessWidget {
  const PaymentMethodScreen({super.key});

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
        title: Obx(() => Text(
          "Grand Total: ₹${controller.grandTotal.value.toInt()}",
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        )),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                
                // Recommended Section
                _buildSectionContainer(
                  title: "RECOMMENDED",
                  children: [
                    _buildPaymentOption(
                      title: "Google Pay UPI",
                      image: "https://img.icons8.com/color/48/000000/google-pay-india.png",
                      controller: controller,
                    ),
                    const Divider(height: 1),
                    _buildPaymentOption(
                      title: "Paytm UPI",
                      image: "https://www.vectorlogo.zone/logos/paytm/paytm-ar21.png",
                      controller: controller,
                    ),
                  ],
                ),
                
                const SizedBox(height: 25),
                
                // Cards Section
                _buildSectionContainer(
                  title: "CARDS",
                  children: [
                    _buildAddOption(
                      title: "Add credit or debit cards",
                      icon: Icons.credit_card_rounded,
                    ),
                  ],
                ),
                
                const SizedBox(height: 25),
                
                // Net Banking Section
                _buildSectionContainer(
                  title: "NET BANKING",
                  children: [
                    _buildAddOption(
                      title: "Netbanking",
                      icon: Icons.account_balance_rounded,
                    ),
                  ],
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
                onPressed: () => controller.continueToSummary(),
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
      ),
    );
  }

  Widget _buildSectionContainer({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 15, bottom: 5),
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xff94a3b8),
                letterSpacing: 0.8,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String image,
    required CheckoutController controller,
  }) {
    return Obx(() {
      final isSelected = controller.selectedPaymentMethod.value == title;
      return GestureDetector(
        onTap: () => controller.selectPaymentMethod(title),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          color: Colors.transparent, // For better hit testing
          child: Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xfff1f5f9)),
                  image: DecorationImage(
                    image: NetworkImage(image),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff44474e),
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: Color(0xff004d4d))
              else
                const Icon(Icons.chevron_right, color: Color(0xffcbd5e1)),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildAddOption({required String title, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xff44474e), size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: const Color(0xff44474e),
              ),
            ),
          ),
          Text(
            "ADD",
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xff22c55e),
            ),
          ),
        ],
      ),
    );
  }
}
