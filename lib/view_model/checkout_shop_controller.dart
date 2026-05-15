import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cart_controller.dart';
import '../../res/routes/routes_name.dart';

class CheckoutShopController extends GetxController {
  final RxString selectedShippingMethod = "Standard".obs;
  final RxString selectedPaymentTab = "Card".obs; // Card, UPI, Banking

  // Mock Address
  // Structured Address
  final RxString addressType = "Home".obs;
  final RxString street = "24 Serenity Lane".obs;
  final RxString city = "Aura Valley".obs;
  final RxString state = "Wellness District".obs;
  final RxString pincode = "90210".obs;

  final CartController cartController = Get.find<CartController>();
  
  // Dynamic totals
  double get subtotal => cartController.subtotal;
  double get shipping => selectedShippingMethod.value == "Express" ? 250.0 : 0.0;
  double get tax => subtotal * 0.08;
  double get total => subtotal + shipping + tax;

  void selectShippingMethod(String method) {
    selectedShippingMethod.value = method;
  }

  void selectPaymentTab(String tab) {
    selectedPaymentTab.value = tab;
  }

  void editAddress() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(25),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Shipping Destination", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _buildAddressField("Street Address", street),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: _buildAddressField("City", city)),
                  const SizedBox(width: 15),
                  Expanded(child: _buildAddressField("Pincode", pincode)),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff004d4d),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text("Save Address", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildAddressField(String label, RxString value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xff64748b))),
        const SizedBox(height: 8),
        TextField(
          onChanged: (v) => value.value = v,
          controller: TextEditingController(text: value.value)..selection = TextSelection.fromPosition(TextPosition(offset: value.value.length)),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xfff8fafc),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          ),
          style: GoogleFonts.inter(fontSize: 14),
        ),
      ],
    );
  }

  Future<void> processPayment() async {
    await cartController.checkout(
      {
        'addressType': addressType.value,
        'street': street.value,
        'city': city.value,
        'state': state.value,
        'pincode': pincode.value,
      },
      selectedShippingMethod.value,
    );
  }

  void onBack() {
    Get.back();
  }
}
