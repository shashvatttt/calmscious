import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/models/book_model.dart';

class FormatSelectionDialog extends StatefulWidget {
  final BookModel book;
  final Function(String format, double price) onConfirm;

  const FormatSelectionDialog({
    super.key,
    required this.book,
    required this.onConfirm,
  });

  @override
  State<FormatSelectionDialog> createState() => _FormatSelectionDialogState();
}

class _FormatSelectionDialogState extends State<FormatSelectionDialog> {
  int selectedIndex = 0;

  late final List<Map<String, dynamic>> formats;

  @override
  void initState() {
    super.initState();
    formats = [
      {
        'type': 'Hardcopy',
        'description': 'Linen cover, premium paper',
        'price': widget.book.hardcopyPrice.toDouble(),
        'icon': Icons.menu_book_rounded,
      },
      {
        'type': 'E-book',
        'description': 'EPUB, PDF, & Kindle formats',
        'price': widget.book.softcopyPrice.toDouble(),
        'icon': Icons.tablet_android_rounded,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Choose Your\nFormat",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xff0f172a),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Select how you'd like to experience\nthis journey",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xff64748b),
              ),
            ),
            const SizedBox(height: 25),
            
            // Format Options
            ...List.generate(formats.length, (index) {
              final isSelected = selectedIndex == index;
              return GestureDetector(
                onTap: () => setState(() => selectedIndex = index),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xfff1f5f9) : const Color(0xfff8fafc),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? const Color(0xff39d2d2).withOpacity(0.3) : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          formats[index]['icon'] as IconData,
                          color: const Color(0xff004d4d),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formats[index]['type'] as String,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xff0f172a),
                              ),
                            ),
                            Text(
                              formats[index]['description'] as String,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: const Color(0xff64748b),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "₹${(formats[index]['price'] as double).toInt()}",
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xff004d4d),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            
            const SizedBox(height: 25),
            
            // Confirm Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () => widget.onConfirm(
                  formats[selectedIndex]['type'] as String,
                  formats[selectedIndex]['price'] as double,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff004d4d),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  "Confirm & Add to Cart",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 15),
            
            // Cancel Button
            TextButton(
              onPressed: () => Get.back(),
              child: Text(
                "CANCEL",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff94a3b8),
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
