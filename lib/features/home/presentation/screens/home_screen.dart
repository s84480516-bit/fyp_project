import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../product_scanner/presentation/providers/scanner_provider.dart';
import '../../../product_scanner/domain/entities/product.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final scannerProvider = context.watch<ScannerProvider>();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Container(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 6.h,
            left: 18.w,
            right: 18.w,
            bottom: 10.h,
          ),
          child: Row(
            children: [
              // Brand Logo & Icon
              Container(
                padding: EdgeInsets.all(7.r),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          'ScanEth',
                          style: TextStyle(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                            letterSpacing: -0.5,
                          ),
                        ),
                        5.wt,
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'AI',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Ethical Consumer Intelligence',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                      ),
                    ),
                  ],
                ),
              ),
              // Palestine Solidarity Pill
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE53935).withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🇵🇸', style: TextStyle(fontSize: 12)),
                    4.wt,
                    Text(
                      'No Thanks',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFD32F2F),
                      ),
                    ),
                  ],
                ),
              ),
              6.wt,
              // Theme Toggle
              IconButton(
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  size: 20.sp,
                  color: isDark ? Colors.amber : Colors.black87,
                ),
                onPressed: () => themeProvider.toggleTheme(),
                tooltip: 'Toggle Theme',
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Marketing Banner
            _buildHeroMarketingBanner(context, isDark),

            20.ht,

            // Quick Call-to-Action Bar (Start Scanning & Manual Search)
            _buildActionButtons(context, isDark),

            24.ht,

            // Palestine Boycott Spotlight Feature Banner (No Thanks Style)
            _buildPalestineSpotlightBanner(context, isDark),

            22.ht,

            // Marketing Feature Grid: What the app does
            Text(
              'What ScanEth AI Does',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            4.ht,
            Text(
              'Your all-in-one ethical shopping companion powered by open data.',
              style: TextStyle(
                fontSize: 13.sp,
                color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
              ),
            ),

            14.ht,

            _buildFeatureCards(isDark),

            24.ht,

            // Interactive Instant Demo Shelf
            _buildInstantDemoShelf(context, scannerProvider, isDark),

            24.ht,

            // Impact & Solidarity Counter
            _buildImpactBanner(isDark),

            24.ht,
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: isDark ? Colors.white54 : Colors.black45,
        onTap: (index) {
          if (index == 0) {
            // Already on home
          } else if (index == 1) {
            // Open camera scanner
            context.push(RouteNames.scanner);
          } else if (index == 2) {
            // Open search in scanner screen tab 1
            scannerProvider.setNavIndex(1);
            context.push(RouteNames.scanner);
          } else if (index == 3) {
            // Open alternatives / history
            context.push(RouteNames.alternatives);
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
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.eco_rounded),
            label: 'Alternatives',
          ),
        ],
      ),
    );
  }

  /// High-converting hero marketing banner
  Widget _buildHeroMarketingBanner(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1B3B20), const Color(0xFF122415)]
              : [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'ETHICAL SHOPPING',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              8.wt,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFD32F2F),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'PALESTINE SOLIDARITY',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          12.ht,
          Text(
            'Scan Smarter.\nShop Ethically.',
            style: TextStyle(
              fontSize: 26.sp,
              fontWeight: FontWeight.w900,
              height: 1.15,
              color: isDark ? Colors.white : const Color(0xFF1B5E20),
              letterSpacing: -0.5,
            ),
          ),
          10.ht,
          Text(
            'Instant barcode intelligence to detect boycotted brands tied to occupied Palestine, analyze toxic chemical additives, and discover ethical alternatives.',
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.45,
              color: isDark ? Colors.white70 : const Color(0xFF2E7D32),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Two primary action buttons: [START SCANNING] & [MANUAL SEARCH]
  Widget _buildActionButtons(BuildContext context, bool isDark) {
    return Column(
      children: [
        // Big Primary Button: START SCANNING
        SizedBox(
          width: double.infinity,
          height: 56.h,
          child: ElevatedButton.icon(
            onPressed: () {
              context.push(RouteNames.scanner);
            },
            icon: Icon(
              Icons.camera_alt_rounded,
              size: 22.sp,
              color: Colors.white,
            ),
            label: Text(
              'START SCANNING',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              shadowColor: AppColors.primary.withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),

        12.ht,

        // Secondary Button: MANUAL SEARCH
        SizedBox(
          width: double.infinity,
          height: 50.h,
          child: OutlinedButton.icon(
            onPressed: () {
              final scanner = context.read<ScannerProvider>();
              scanner.setNavIndex(1);
              context.push(RouteNames.scanner);
            },
            icon: Icon(
              Icons.search_rounded,
              size: 20.sp,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
            label: Text(
              'SEARCH DATABASE MANUALLY',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkText : AppColors.lightText,
                letterSpacing: 0.5,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.border,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Palestine Spotlight Banner (No Thanks Style)
  Widget _buildPalestineSpotlightBanner(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEF9A9A), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE53935).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: const BoxDecoration(
                  color: Color(0xFFE53935),
                  shape: BoxShape.circle,
                ),
                child: const Text('🇵🇸', style: TextStyle(fontSize: 16)),
              ),
              10.wt,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NO! THANKS — BOYCOTT RADAR',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFC62828),
                        letterSpacing: 0.5,
                      ),
                    ),
                    2.ht,
                    Text(
                      'Official BDS & UN Settlement Registries',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFD32F2F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          10.ht,
          Text(
            'Scan any barcode to verify if the parent corporation operates in illegal Israeli settlements, provides direct military support, or is complicit in the occupation of Palestine.',
            style: TextStyle(
              fontSize: 12.sp,
              height: 1.4,
              color: const Color(0xFF37474F),
              fontWeight: FontWeight.w500,
            ),
          ),
          12.ht,
          Row(
            children: [
              Text(
                'Includes documented proof citations',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFC62828),
                ),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_rounded, size: 16.sp, color: const Color(0xFFC62828)),
            ],
          ),
        ],
      ),
    );
  }

  /// 4 Feature Highlight Cards explaining what the app does
  Widget _buildFeatureCards(bool isDark) {
    final features = [
      {
        'icon': Icons.gavel_rounded,
        'color': const Color(0xFFE53935),
        'title': 'Palestine Boycott Tracker',
        'desc': 'Verified BDS & UN database checks with proof links for companies complicit in occupation.',
      },
      {
        'icon': Icons.biotech_rounded,
        'color': const Color(0xFF2E7D32),
        'title': 'Ingredient Safety Audit',
        'desc': 'Identifies harmful additives, hidden alcohol, gelatin, and ultra-processed NOVA scores.',
      },
      {
        'icon': Icons.swap_horiz_rounded,
        'color': const Color(0xFF00897B),
        'title': 'Ethical Alternatives',
        'desc': 'Instantly recommends boycott-free, Fairtrade, and local cooperative alternatives.',
      },
      {
        'icon': Icons.forest_rounded,
        'color': const Color(0xFF388E3C),
        'title': 'Carbon & Waste Impact',
        'desc': 'Measures personal CO₂ reductions, palm oil avoidance, and ethical sustainability points.',
      },
    ];

    return Column(
      children: features.map((f) {
        return Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: (f['color'] as Color).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  f['icon'] as IconData,
                  color: f['color'] as Color,
                  size: 22.sp,
                ),
              ),
              12.wt,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f['title'] as String,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                    ),
                    4.ht,
                    Text(
                      f['desc'] as String,
                      style: TextStyle(
                        fontSize: 12.sp,
                        height: 1.35,
                        color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// Interactive Instant Demo Shelf
  Widget _buildInstantDemoShelf(
    BuildContext context,
    ScannerProvider provider,
    bool isDark,
  ) {
    final demos = [
      {
        'title': '🥛 Oatly Barista',
        'barcode': '7394376616030',
        'status': '🟢 Safe Choice',
        'isAlert': false,
      },
      {
        'title': '🍫 Nesquik (Nestlé)',
        'barcode': '7613035345678',
        'status': '🇵🇸 Boycott Flag',
        'isAlert': true,
      },
      {
        'title': '🥤 Coca-Cola',
        'barcode': '5449000000996',
        'status': '🇵🇸 Boycott Flag',
        'isAlert': true,
      },
      {
        'title': '🍵 Clipper Organic Tea',
        'barcode': '5010029000100',
        'status': '🟢 100% Fairtrade',
        'isAlert': false,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Try Scanning Instantly (Quick Demo)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
            ),
          ],
        ),
        4.ht,
        Text(
          'Tap any sample product to experience real-time ethical analysis:',
          style: TextStyle(
            fontSize: 12.sp,
            color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
          ),
        ),
        12.ht,
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: demos.map((d) {
            final isAlert = d['isAlert'] as bool;
            return InkWell(
              onTap: () {
                final barcode = d['barcode'] as String;
                provider.onBarcodeDetected(barcode).then((product) {
                  if (product != null && context.mounted) {
                    context.push(RouteNames.productDetails, extra: product);
                  }
                });
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isAlert
                      ? const Color(0xFFFFEBEE)
                      : AppColors.safeLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isAlert
                        ? const Color(0xFFEF9A9A)
                        : AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      d['title'] as String,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: isAlert ? const Color(0xFFC62828) : AppColors.primary,
                      ),
                    ),
                    8.wt,
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: isAlert ? const Color(0xFFC62828) : AppColors.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        d['status'] as String,
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Impact banner highlighting user voice & community solidarity
  Widget _buildImpactBanner(bool isDark) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2420) : const Color(0xFFF1F8E9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.public_rounded, color: AppColors.primary, size: 20.sp),
              8.wt,
              Text(
                'Your Voice is Powerful!',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          8.ht,
          Text(
            'Every ethical choice supports human rights, conscious production, and transparent supply chains worldwide.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              height: 1.4,
              color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
            ),
          ),
          14.ht,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildImpactStat('1.2M+', 'Products Audited', isDark),
              Container(width: 1, height: 28.h, color: Colors.grey.withValues(alpha: 0.3)),
              _buildImpactStat('450k+', 'Boycotts Avoided', isDark),
              Container(width: 1, height: 28.h, color: Colors.grey.withValues(alpha: 0.3)),
              _buildImpactStat('100%', 'Independent', isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImpactStat(String value, String label, bool isDark) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
          ),
        ),
        2.ht,
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
          ),
        ),
      ],
    );
  }
}
