import 'package:flutter/material.dart';
import '../models/quote.dart';
import '../theme/app_theme.dart';

class QuoteBannerCard extends StatelessWidget {
  const QuoteBannerCard({
    super.key,
    required this.quote,
    required this.onRefresh,
  });

  final Quote? quote;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.primarySoft;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.primaryBorder;

    final text = quote?.quote ??
        'Konsistensi kecil setiap hari menghasilkan perubahan besar dalam jangka panjang.';
    final author = quote?.author ?? 'James Clear';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'KUTIPAN HARI INI',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: primary,
                ),
              ),
              InkWell(
                onTap: onRefresh,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(Icons.refresh_rounded, size: 16, color: primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '“$text”',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            '— $author',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}
