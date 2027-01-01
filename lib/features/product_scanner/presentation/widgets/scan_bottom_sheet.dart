import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/responsive_extension.dart';

class ScanBottomSheet extends StatelessWidget {
  final bool isTorchOn;
  final VoidCallback onToggleTorch;
  final VoidCallback onReset;
  final VoidCallback? onManualEntry;
  final VoidCallback? onPickImage;

  const ScanBottomSheet({
    super.key,
    required this.isTorchOn,
    required this.onToggleTorch,
    required this.onReset,
    this.onManualEntry,
    this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(26),
          topRight: Radius.circular(26),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.center_focus_strong_rounded,
                color: AppColors.primary,
                size: 18.sp,
              ),
              8.wt,
              Flexible(
                child: Text(
                  'Align any barcode within the frame',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ),
            ],
          ),

          14.ht,

          Row(
            children: [
              Expanded(
                child: _ActionTile(
                  icon: isTorchOn
                      ? Icons.flashlight_on_rounded
                      : Icons.flashlight_off_rounded,
                  label: isTorchOn ? 'On' : 'Flash',
                  isActive: isTorchOn,
                  isDark: isDark,
                  onTap: onToggleTorch,
                ),
              ),
              if (onPickImage != null) ...[
                8.wt,
                Expanded(
                  child: _ActionTile(
                    icon: Icons.photo_library_outlined,
                    label: 'Photo',
                    isDark: isDark,
                    onTap: onPickImage!,
                  ),
                ),
              ],
              if (onManualEntry != null) ...[
                8.wt,
                Expanded(
                  child: _ActionTile(
                    icon: Icons.dialpad_rounded,
                    label: 'Code',
                    isDark: isDark,
                    onTap: onManualEntry!,
                  ),
                ),
              ],
              8.wt,
              Expanded(
                child: _ActionTile(
                  icon: Icons.refresh_rounded,
                  label: 'Reset',
                  isDark: isDark,
                  onTap: onReset,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final bool isActive;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.isDark,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppColors.primary;
    final defaultColor = isDark ? AppColors.darkText : AppColors.lightText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.12)
              : (isDark ? const Color(0xFF232C36) : const Color(0xFFF3F5F7)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive
                ? activeColor
                : (isDark ? AppColors.darkBorder : AppColors.border),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 19.sp,
              color: isActive ? activeColor : defaultColor,
            ),
            4.ht,
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: isActive ? activeColor : defaultColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
