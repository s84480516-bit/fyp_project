import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/buttons/app_back_button.dart';
import '../../../product_scanner/presentation/providers/scanner_provider.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scannerProvider = context.read<ScannerProvider>();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text(
          'About ScanEth AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(18.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand Mission Card (Deep Slate Blue Accent)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [const Color(0xFF1A2838), const Color(0xFF15202B)]
                          : [AppColors.accent, AppColors.accentMedium],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(9.r),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.eco_rounded,
                              color: Colors.white,
                              size: 22.sp,
                            ),
                          ),
                          12.wt,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ScanEth AI',
                                  style: TextStyle(
                                    fontSize: 19.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'Ethical & Ingredient Intelligence',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      14.ht,
                      Text(
                        'ScanEth AI empowers everyday shoppers to verify product ethics, inspect ingredients, check Palestine boycott registries with verified proof, and discover English-labeled ethical alternatives available in Pakistan.',
                        style: TextStyle(
                          fontSize: 13.sp,
                          height: 1.5,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),

                22.ht,

                Text(
                  'Core Capabilities',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                12.ht,

                _buildModuleCard(
                  context: context,
                  isDark: isDark,
                  icon: Icons.qr_code_scanner_rounded,
                  accentColor: AppColors.primary,
                  title: 'Real-Time Barcode Scanner',
                  description:
                      'Scans both global brands and local Pakistani products using Open Food Facts, Open Beauty Facts, Open Products Facts, UPCitemdb, and custom local entries.',
                  actionLabel: 'Open Scanner',
                  onTap: () {
                    scannerProvider.setNavIndex(0);
                    context.push(RouteNames.scanner);
                  },
                ),

                _buildModuleCard(
                  context: context,
                  isDark: isDark,
                  icon: Icons.flag_rounded,
                  accentColor: AppColors.boycott,
                  title: 'Palestine Boycott Verification',
                  description:
                      'Audits parent companies against UN settlement databases and live BDS/TechForPalestine registries with exact ownership reasons and proof links.',
                  actionLabel: 'Scan a Brand',
                  onTap: () {
                    scannerProvider.setNavIndex(0);
                    context.push(RouteNames.scanner);
                  },
                ),

                _buildModuleCard(
                  context: context,
                  isDark: isDark,
                  icon: Icons.biotech_outlined,
                  accentColor: AppColors.accentMedium,
                  title: 'Ingredient & Health Safety',
                  description:
                      'Breaks down ingredients into Safe, Attention, or Harmful with NOVA processing group, Eco-Score, and palm oil checks.',
                  actionLabel: 'Search Products',
                  onTap: () {
                    scannerProvider.setNavIndex(1);
                    context.push(RouteNames.scanner);
                  },
                ),

                _buildModuleCard(
                  context: context,
                  isDark: isDark,
                  icon: Icons.compare_arrows_rounded,
                  accentColor: AppColors.gold,
                  title: 'Pakistan Ethical Alternatives',
                  description:
                      'Compare conventional products directly with boycott-free, English-labeled alternatives available across Pakistan.',
                  actionLabel: 'View Comparisons',
                  onTap: () => context.push(RouteNames.alternatives),
                ),

                24.ht,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModuleCard({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required Color accentColor,
    required String title,
    required String description,
    required String actionLabel,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(9.r),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 20.sp),
              ),
              12.wt,
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ),
            ],
          ),
          10.ht,
          Text(
            description,
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.45,
              color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
            ),
          ),
          10.ht,
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onTap,
              icon: Icon(Icons.arrow_forward_rounded, size: 16.sp, color: accentColor),
              label: Text(
                actionLabel,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
