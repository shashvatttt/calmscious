import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../view_model/return_gift_controller.dart';

class ReturnGiftScreen extends StatelessWidget {
  const ReturnGiftScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReturnGiftController());
    final order = controller.order;

    if (order == null) {
      return const Scaffold(body: Center(child: Text("Invalid Order")));
    }

    return Scaffold(
      backgroundColor: const Color(0xfff8fafc),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff004d4d)),
          onPressed: () => controller.onBack(),
        ),
        title: Text(
          "Return / Refund",
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xff004d4d),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: Text(
                "Gift Return Request",
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff004d4d),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  "Help us make things right with your sanctuary experience.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xff64748b),
                    height: 1.5,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Selected Order Summary
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "ORDER #${order.readableOrderId}",
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff94a3b8),
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...order.orderItems.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      "${item.quantity}x ${item.nameSnapshot}",
                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xff004d4d)),
                    ),
                  )),
                  const Divider(),
                  Text(
                    "Ordered on ${DateFormat('MMM d, yyyy').format(order.createdAt)}",
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xff64748b)),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 35),
            
            // Reason section
            Obx(() => Column(
              children: [
                _buildTypeSelector(controller),
                const SizedBox(height: 35),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xff004d4d),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Icon(Icons.help_outline, color: Colors.white, size: 14),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "Reason for return",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xff004d4d),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                _buildReasonOption(
                  "Defective item", 
                  "The item is not functioning as intended.", 
                  controller
                ),
                const SizedBox(height: 15),
                _buildReasonOption(
                  "Damaged in transit", 
                  "External packaging or product arrived broken.", 
                  controller
                ),
                const SizedBox(height: 15),
                _buildReasonOption(
                  "Not what I expected", 
                  "Product differs from description or images.", 
                  controller
                ),
              ],
            )),
            
            const SizedBox(height: 35),
            
            // Additional details
            Row(
              children: [
                const Icon(Icons.edit_note, color: Color(0xff004d4d), size: 24),
                const SizedBox(width: 10),
                Text(
                  "Additional Details",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff004d4d),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                controller: controller.detailsController,
                maxLines: 4,
                decoration: InputDecoration.collapsed(
                  hintText: "Please tell us more about the issue...",
                  hintStyle: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xff94a3b8),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              height: 60,
              child: Obx(() => ElevatedButton(
                onPressed: controller.isLoading.value ? null : () => controller.submitReturn(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff004d4d),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: controller.isLoading.value 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Initiate Gift Return",
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                      ],
                    ),
              )),
            ),
            
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Text(
                "Your request will be reviewed within 24 hours. Refunds are processed to the original payment method.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: const Color(0xff64748b),
                  height: 1.5,
                ),
              ),
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector(ReturnGiftController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xffe2e8f0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => controller.requestType.value = 'REFUND',
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: controller.requestType.value == 'REFUND' ? const Color(0xff004d4d) : Colors.transparent,
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                ),
                alignment: Alignment.center,
                child: Text(
                  "Refund",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: controller.requestType.value == 'REFUND' ? Colors.white : const Color(0xff64748b),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => controller.requestType.value = 'REPLACEMENT',
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: controller.requestType.value == 'REPLACEMENT' ? const Color(0xff004d4d) : Colors.transparent,
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(14)),
                ),
                alignment: Alignment.center,
                child: Text(
                  "Replacement",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: controller.requestType.value == 'REPLACEMENT' ? Colors.white : const Color(0xff64748b),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonOption(String title, String subtitle, ReturnGiftController controller) {

    bool isSelected = controller.selectedReason.value == title;
    
    return GestureDetector(
      onTap: () => controller.selectReason(title),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xffd1f5f9) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? const Color(0xff004d4d) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff004d4d),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: const Color(0xff64748b),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xff004d4d), size: 20)
            else
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xffcbd5e1), width: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
