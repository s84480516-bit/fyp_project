import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../product_scanner/presentation/providers/scanner_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showFeatureDetailSheet({
    required BuildContext context,
    required IconData icon,
    required Color accentColor,
    required String title,
    required String subtitle,
    required List<String> highlights,
    required String ctaLabel,
    required VoidCallback onCtaTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 18.h),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: accentColor, size: 24.sp),
                  ),
                  12.wt,
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                    ),
                  ),
                ],
              ),
              12.ht,
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13.sp,
                  height: 1.45,
                  color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                ),
              ),
              14.ht,
              ...highlights.map(
                (point) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 17.sp,
                        color: accentColor,
                      ),
                      8.wt,
                      Expanded(
                        child: Text(
                          point,
                          style: TextStyle(
                            fontSize: 13.sp,
                            height: 1.35,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              16.ht,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    onCtaTap();
                  },
                  icon: Icon(Icons.arrow_forward_rounded, size: 18.sp),
                  label: Text(
                    ctaLabel,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openQuickDemoProduct(
    BuildContext context,
    String barcode,
  ) async {
    final scannerProvider = context.read<ScannerProvider>();
    final authProvider = context.read<AuthProvider>();
    final product = await scannerProvider.onBarcodeDetected(barcode);
    if (product != null && context.mounted) {
      await authProvider.recordScan(isBoycotted: product.isBoycotted);
      if (context.mounted) {
        context.push(RouteNames.productDetails, extra: product);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider>();
    final scannerProvider = context.watch<ScannerProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Section with Natural Food Backdrop & Soft Opacity Overlay
            _buildHeroSection(context, isDark, themeProvider, authProvider),

            // Main Content Body
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Account / Auth Strip (when not signed in, or quick greeting when signed in)
                      if (user == null) ...[
                        _buildAuthStrip(context, isDark),
                        22.ht,
                      ],

                      // Interactive App Overview & Feature CTAs
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'How ScanEth AI Works',
                              style: TextStyle(
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.darkText : AppColors.lightText,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              _showFeatureDetailSheet(
                                context: context,
                                icon: Icons.info_outline_rounded,
                                accentColor: AppColors.primary,
                                title: 'About ScanEth AI',
                                subtitle:
                                    'ScanEth AI helps everyday shoppers verify food & consumer goods in seconds before buying.',
                                highlights: const [
                                  'Live barcode scanning across 3M+ global products via Open Food Facts.',
                                  'Verified Palestine boycott registry checks with primary source citations.',
                                  'Ingredient safety breakdown for additives, allergens, and NOVA processing.',
                                  'Side-by-side ethical alternative comparisons with lower carbon impact.',
                                ],
                                ctaLabel: 'Open Barcode Scanner',
                                onCtaTap: () {
                                  scannerProvider.setNavIndex(0);
                                  context.push(RouteNames.scanner);
                                },
                              );
                            },
                            icon: Icon(Icons.info_outline_rounded, size: 16.sp),
                            label: const Text('About App'),
                          ),
                        ],
                      ),
                      8.ht,

                      _buildFeatureActionTile(
                        context: context,
                        isDark: isDark,
                        icon: Icons.qr_code_scanner_rounded,
                        accentColor: AppColors.primary,
                        title: 'Scan Any Product Barcode',
                        subtitle: 'Instant camera scan or manual brand lookup',
                        onTap: () {
                          _showFeatureDetailSheet(
                            context: context,
                            icon: Icons.qr_code_scanner_rounded,
                            accentColor: AppColors.primary,
                            title: 'Real-Time Barcode Scanner',
                            subtitle:
                                'Point your camera at any grocery barcode or search manually by product name to view a complete ethical & nutrition report.',
                            highlights: const [
                              'Supports EAN-13, UPC-A, and QR product barcodes.',
                              'Works with flashlight control in dim aisles.',
                              'Automatically saves your recent scan history.',
                            ],
                            ctaLabel: 'Scan Product Now',
                            onCtaTap: () {
                              scannerProvider.setNavIndex(0);
                              context.push(RouteNames.scanner);
                            },
                          );
                        },
                      ),

                      _buildFeatureActionTile(
                        context: context,
                        isDark: isDark,
                        icon: Icons.flag_outlined,
                        accentColor: AppColors.boycott,
                        title: 'Palestine Boycott Verification',
                        subtitle: 'Inspect parent brand ties with verified proof',
                        onTap: () {
                          _showFeatureDetailSheet(
                            context: context,
                            icon: Icons.flag_outlined,
                            accentColor: AppColors.boycott,
                            title: 'Boycott & Sourcing Audit',
                            subtitle:
                                'Verify whether a product\'s parent company is listed on Palestine solidarity boycotts, UN settlement databases, or labor watchlists.',
                            highlights: const [
                              'Shows exact parent corporation and subsidiary ownership.',
                              'Explains why the brand is boycotted in solidarity with Palestine.',
                              'Provides source citations and links you to safe alternatives.',
                            ],
                            ctaLabel: 'View Sample Boycott Report',
                            onCtaTap: () => context.push(RouteNames.boycottAnalysis),
                          );
                        },
                      ),

                      _buildFeatureActionTile(
                        context: context,
                        isDark: isDark,
                        icon: Icons.biotech_outlined,
                        accentColor: const Color(0xFF00897B),
                        title: 'Ingredient & Health Safety',
                        subtitle: 'Toxicology, palm oil & additive breakdown',
                        onTap: () {
                          _showFeatureDetailSheet(
                            context: context,
                            icon: Icons.biotech_outlined,
                            accentColor: const Color(0xFF00897B),
                            title: 'Ingredient Safety Analysis',
                            subtitle:
                                'Every ingredient is categorized as Safe, Needs Attention, or Harmful so you know exactly what goes into your cart.',
                            highlights: const [
                              'Flags artificial dyes, synthetic preservatives, and palm oil.',
                              'Displays Eco-Score, Nutri-Score, and NOVA processing group.',
                              'Tap any ingredient to inspect sourcing and dietary notes.',
                            ],
                            ctaLabel: 'Inspect Sample Product',
                            onCtaTap: () => context.push(RouteNames.productDetails),
                          );
                        },
                      ),

                      _buildFeatureActionTile(
                        context: context,
                        isDark: isDark,
                        icon: Icons.compare_arrows_rounded,
                        accentColor: AppColors.primary,
                        title: 'Compare Ethical Alternatives',
                        subtitle: 'Side-by-side swaps before you even scan',
                        onTap: () {
                          _showFeatureDetailSheet(
                            context: context,
                            icon: Icons.compare_arrows_rounded,
                            accentColor: AppColors.primary,
                            title: 'Side-by-Side Comparisons',
                            subtitle:
                                'See how conventional supermarket brands compare against boycott-free, Fairtrade, and lower-carbon alternatives.',
                            highlights: const [
                              'Compare Ethics Score, Boycott Status, and Sugar/Additives.',
                              'Browse curated comparisons anytime—even before scanning.',
                              'Switch to independent and sustainable brands effortlessly.',
                            ],
                            ctaLabel: 'Explore Comparisons',
                            onCtaTap: () => context.push(RouteNames.alternatives),
                          );
                        },
                      ),

                      18.ht,

                      // Quick Sample Scans (Clean Icon Chips - No Emojis)
                      Text(
                        'Try a Sample Product',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkText : AppColors.lightText,
                        ),
                      ),
                      4.ht,
                      Text(
                        'Tap an item below to preview an instant ethical report.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                        ),
                      ),
                      12.ht,

                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: [
                          _buildSampleChip(
                            context: context,
                            isDark: isDark,
                            icon: Icons.local_cafe_outlined,
                            label: 'Oatly Barista',
                            statusLabel: 'Safe',
                            isAlert: false,
                            onTap: () => _openQuickDemoProduct(context, '7394376616030'),
                          ),
                          _buildSampleChip(
                            context: context,
                            isDark: isDark,
                            icon: Icons.cookie_outlined,
                            label: 'Nesquik (Nestle)',
                            statusLabel: 'Boycott',
                            isAlert: true,
                            onTap: () => _openQuickDemoProduct(context, '7613035345678'),
                          ),
                          _buildSampleChip(
                            context: context,
                            isDark: isDark,
                            icon: Icons.local_drink_outlined,
                            label: 'Coca-Cola',
                            statusLabel: 'Boycott',
                            isAlert: true,
                            onTap: () => _openQuickDemoProduct(context, '5449000000996'),
                          ),
                          _buildSampleChip(
                            context: context,
                            isDark: isDark,
                            icon: Icons.emoji_food_beverage_outlined,
                            label: 'Clipper Tea',
                            statusLabel: 'Fairtrade',
                            isAlert: false,
                            onTap: () => _openQuickDemoProduct(context, '5010029000100'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: isDark ? Colors.white54 : Colors.black45,
        onTap: (index) {
          if (index == 1) {
            scannerProvider.setNavIndex(0);
            context.push(RouteNames.scanner);
          } else if (index == 2) {
            context.push(RouteNames.alternatives);
          } else if (index == 3) {
            context.push(RouteNames.profile);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner_rounded),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.compare_arrows_rounded),
            label: 'Alternatives',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(
    BuildContext context,
    bool isDark,
    ThemeProvider themeProvider,
    AuthProvider authProvider,
  ) {
    final user = authProvider.currentUser;
    final scannerProvider = context.read<ScannerProvider>();

    return Stack(
      children: [
        // Food photography backdrop
        Positioned.fill(
          child: Image.asset(
            AppAssets.foodBackdrop,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFF1A2E1E),
            ),
          ),
        ),
        // Balanced dark opacity + bottom fade overlay for crisp readability
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.65),
                  Colors.black.withValues(alpha: 0.58),
                  Colors.black.withValues(alpha: 0.78),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top App Bar Row
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.eco_rounded,
                            color: Colors.white,
                            size: 20.sp,
                          ),
                        ),
                        10.wt,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ScanEth AI',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Text(
                                'Ethical Shopping Companion',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => themeProvider.toggleTheme(isDark),
                          icon: Icon(
                            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                            color: Colors.white,
                            size: 20.sp,
                          ),
                          tooltip: 'Toggle Theme',
                        ),
                        InkWell(
                          onTap: () {
                            if (user != null) {
                              context.push(RouteNames.profile);
                            } else {
                              context.push(RouteNames.login);
                            }
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  user != null
                                      ? Icons.account_circle_rounded
                                      : Icons.login_rounded,
                                  color: Colors.white,
                                  size: 16.sp,
                                ),
                                5.wt,
                                Text(
                                  user != null ? user.initials : 'Sign In',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    24.ht,

                    if (user != null) ...[
                      Text(
                        'Hello, ${user.name.split(' ').first}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary,
                        ),
                      ),
                      4.ht,
                    ],

                    Text(
                      'Know What You Buy.\nChoose With Integrity.',
                      style: TextStyle(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),

                    10.ht,

                    Text(
                      'Scan barcodes in seconds to verify ingredients, check Palestine boycott status, and discover cleaner alternatives.',
                      style: TextStyle(
                        fontSize: 13.sp,
                        height: 1.45,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),

                    20.ht,

                    // Primary Action Buttons
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              scannerProvider.setNavIndex(0);
                              context.push(RouteNames.scanner);
                            },
                            icon: Icon(Icons.qr_code_scanner_rounded, size: 19.sp),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Scan Product',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        10.wt,
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              scannerProvider.setNavIndex(1);
                              context.push(RouteNames.scanner);
                            },
                            icon: Icon(Icons.search_rounded, size: 18.sp, color: Colors.white),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Search',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white.withValues(alpha: 0.12),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAuthStrip(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(14.r),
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
              Icon(Icons.account_circle_outlined, color: AppColors.primary, size: 22.sp),
              8.wt,
              Expanded(
                child: Text(
                  'Save your scan history & personal impact',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ),
            ],
          ),
          12.ht,
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push(RouteNames.login),
                  icon: Icon(Icons.login_rounded, size: 17.sp),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Login',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              10.wt,
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.push(RouteNames.signup),
                  icon: Icon(Icons.person_add_outlined, size: 17.sp),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Sign Up',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 10.h),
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

  Widget _buildFeatureActionTile({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required Color accentColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(14.r),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 21.sp),
              ),
              12.wt,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                    ),
                    2.ht,
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                size: 20.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSampleChip({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required String label,
    required String statusLabel,
    required bool isAlert,
    required VoidCallback onTap,
  }) {
    final badgeColor = isAlert ? AppColors.boycott : AppColors.safe;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: badgeColor.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.sp, color: badgeColor),
            6.wt,
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            6.wt,
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  color: badgeColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
