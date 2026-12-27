import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../domain/entities/alternative_product.dart';

class AlternativeProductCard extends StatelessWidget {
  final AlternativeProduct alternative;
  final VoidCallback onViewDetails;
  final VoidCallback onCompare;

  const AlternativeProductCard({
    super.key,
    required this.alternative,
    required this.onViewDetails,
    required this.onCompare,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cleanTags = alternative.tagBadges
        .map((b) => b.replaceAll('🟢', '').trim())
        .where((b) => b.isNotEmpty)
        .take(3)
        .toList();

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Image + Name/Brand + Score Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 60.w,
                height: 60.w,
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.black12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: alternative.imageUrl.isNotEmpty
                      ? Image.network(
                          alternative.imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.eco_rounded,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(
                          Icons.eco_rounded,
                          color: AppColors.primary,
                        ),
                ),
              ),
              14.wt,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alternative.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                    ),
                    3.ht,
                    Text(
                      alternative.brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentMedium,
                      ),
                    ),
                  ],
                ),
              ),
              10.wt,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.safe.withValues(alpha: 0.22)
                      : AppColors.safeLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  alternative.ethicsScore.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w900,
                    color: isDark ? const Color(0xFF81C784) : AppColors.safe,
                  ),
                ),
              ),
            ],
          ),

          12.ht,

          // Single clean benefit highlight
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 14.sp, color: AppColors.gold),
              6.wt,
              Expanded(
                child: Text(
                  alternative.comparisonMetric,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
              ),
            ],
          ),

          8.ht,

          Text(
            alternative.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.4,
              color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
            ),
          ),

          12.ht,

          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: cleanTags.map((badge) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF232C36)
                      : AppColors.accentLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkText : AppColors.accent,
                  ),
                ),
              );
            }).toList(),
          ),

          16.ht,

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCompare,
                  icon: Icon(Icons.compare_arrows_rounded, size: 16.sp),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Compare',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    padding: EdgeInsets.symmetric(vertical: 11.h, horizontal: 6.w),
                    side: BorderSide(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              10.wt,
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onViewDetails,
                  icon: Icon(Icons.visibility_outlined, size: 16.sp),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Details',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(vertical: 11.h, horizontal: 6.w),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
