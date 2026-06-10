import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';

class QuoteCard extends StatelessWidget {
  final String quote;
  final String? author;
  final VoidCallback? onShare;

  const QuoteCard({
    super.key,
    required this.quote,
    this.author,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E2A45), Color(0xFF243050)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.format_quote,
            color: AppColors.gold.withValues(alpha: 0.6),
            size: 36,
          ),
          const SizedBox(height: 12),
          Text(
            quote,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontStyle: FontStyle.italic,
              color: AppColors.whiteOpacity80,
              height: 1.6,
            ),
          ),
          if (author != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Container(width: 24, height: 2, color: AppColors.gold),
                const SizedBox(width: 8),
                Text(
                  author!,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
          ],
          if (onShare != null) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.share_outlined,
                    size: 16, color: AppColors.gold),
                label: Text('Share',
                    style: GoogleFonts.poppins(
                        fontSize: 13, color: AppColors.gold)),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  backgroundColor: AppColors.gold.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
