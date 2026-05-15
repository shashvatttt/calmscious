import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../res/routes/routes_name.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // mongoId is the backend _id used to fetch the receipt
    final args = Get.arguments;
    final String? mongoId = args is Map ? args['mongoId'] as String? : null;

    return Scaffold(
      backgroundColor: const Color(0xfff0f8f9),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),

            // Success Icon
            Container(
              height: 120,
              width: 120,
              decoration: const BoxDecoration(
                color: Color(0xffd7f3f5),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.check_rounded,
                  color: Color(0xff004d4d),
                  size: 60,
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Headline
            Text(
              "Order Placed!",
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: const Color(0xff004d4d),
              ),
            ),

            const SizedBox(height: 25),

            // Subtitle
            Text(
              "Your journey towards mindful living begins here. We've sent a detailed receipt to your registered email.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: const Color(0xff44474e).withOpacity(0.8),
                height: 1.5,
              ),
            ),

            const Spacer(),

            // Continue button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () => Get.offAllNamed(RouteName.homeScreen),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff004d4d),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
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

            const SizedBox(height: 20),

            // View E-Receipt button — only shown when we have a valid order id
            if (mongoId != null && mongoId.isNotEmpty)
              TextButton.icon(
                onPressed: () => Get.toNamed(RouteName.eReceiptScreen, arguments: mongoId),
                icon: const Icon(Icons.receipt_long_rounded, color: Color(0xff004d4d), size: 18),
                label: Text(
                  "View E-Receipt",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d),
                  ),
                ),
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
