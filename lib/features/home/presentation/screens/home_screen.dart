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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider>();
    final scannerProvider = context.read<ScannerProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0E1419),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-Screen Background Image Matching ScanEth AI (Barcode Product Scanning)
          Image.asset(
            AppAssets.scanEthHero,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1B3A26), Color(0xFF0E1B2A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // Editorial Gradient Scrim for Readability while Keeping Image Vivid
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.35, 0.72, 1.0],
                colors: [
                  Colors.black.withValues(alpha: 0.58),
                  Colors.black.withValues(alpha: 0.25),
                  const Color(0xFF0F172A).withValues(alpha: 0.76),
                  const Color(0xFF0F172A).withValues(alpha: 0.94),
                ],
              ),
            ),
          ),

          // Foreground Content (Top Bar + Spacer + Clean CTAs Only)
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 14.h,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Header Bar
                              _buildTopBar(
                                context: context,
                                isDark: isDark,
                                themeProvider: themeProvider,
                                userInitials: user?.initials,
                              ),

                              SizedBox(height: 32.h),

                              // Bottom Clean CTA Cluster (No extra context walls)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Subtle Brand Badge (Warm Gold Accent)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 11.w,
                                      vertical: 5.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.gold.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.gold.withValues(alpha: 0.65),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified_outlined,
                                          size: 13.sp,
                                          color: const Color(0xFFFCD34D),
                                        ),
                                        6.wt,
                                        Text(
                                          user != null
                                              ? 'Welcome, ${user.name.split(' ').first}'
                                              : 'ScanEth AI',
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFFFDE68A),
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  14.ht,

                                  // Crisp Display Headline
                                  Text(
                                    'Shop With\nClarity.',
                                    style: TextStyle(
                                      fontSize: 36.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.08,
                                      color: Colors.white,
                                      letterSpacing: -0.8,
                                    ),
                                  ),

                                  22.ht,

                                  // Primary CTA: Scan Product
                                  SizedBox(
                                    width: double.infinity,
                                    height: 54.h,
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        scannerProvider.setNavIndex(0);
                                        context.push(RouteNames.scanner);
                                      },
                                      icon: Icon(
                                        Icons.qr_code_scanner_rounded,
                                        size: 21.sp,
                                      ),
                                      label: Text(
                                        'Scan Product',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                        elevation: 4,
                                        shadowColor: Colors.black45,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                    ),
                                  ),

                                  12.ht,

                                  // Secondary Icon CTAs: Search • Compare • About
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildGlassActionButton(
                                          icon: Icons.search_rounded,
                                          label: 'Search',
                                          onTap: () {
                                            scannerProvider.setNavIndex(1);
                                            context.push(RouteNames.scanner);
                                          },
                                        ),
                                      ),
                                      10.wt,
                                      Expanded(
                                        child: _buildGlassActionButton(
                                          icon: Icons.compare_arrows_rounded,
                                          label: 'Compare',
                                          onTap: () => context.push(RouteNames.alternatives),
                                        ),
                                      ),
                                      10.wt,
                                      Expanded(
                                        child: _buildGlassActionButton(
                                          icon: Icons.info_outline_rounded,
                                          label: 'About',
                                          onTap: () => context.push(RouteNames.about),
                                        ),
                                      ),
                                    ],
                                  ),

                                  16.ht,

                                  // Login & Sign Up CTAs (or Profile CTA when signed in)
                                  if (user == null)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () => context.push(RouteNames.login),
                                            icon: Icon(
                                              Icons.login_rounded,
                                              size: 17.sp,
                                              color: Colors.white,
                                            ),
                                            label: const FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                'Login',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              backgroundColor: AppColors.accent.withValues(alpha: 0.72),
                                              side: BorderSide(
                                                color: Colors.white.withValues(alpha: 0.35),
                                              ),
                                              padding: EdgeInsets.symmetric(vertical: 13.h),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                            ),
                                          ),
                                        ),
                                        10.wt,
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () => context.push(RouteNames.signup),
                                            icon: Icon(
                                              Icons.person_add_outlined,
                                              size: 17.sp,
                                            ),
                                            label: const FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                'Sign Up',
                                                style: TextStyle(fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.white,
                                              foregroundColor: AppColors.accent,
                                              elevation: 0,
                                              padding: EdgeInsets.symmetric(vertical: 13.h),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        onPressed: () => context.push(RouteNames.profile),
                                        icon: Icon(
                                          Icons.account_circle_outlined,
                                          size: 19.sp,
                                          color: Colors.white,
                                        ),
                                        label: Text(
                                          'My Profile (${user.name})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: AppColors.accent.withValues(alpha: 0.7),
                                          side: BorderSide(
                                            color: Colors.white.withValues(alpha: 0.35),
                                          ),
                                          padding: EdgeInsets.symmetric(vertical: 13.h),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                      ),
                                    ),

                                  8.ht,
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: isDark ? AppColors.darkSubText : AppColors.lightSubText,
        onTap: (index) {
          if (index == 1) {
            scannerProvider.setNavIndex(0);
            context.push(RouteNames.scanner);
          } else if (index == 2) {
            context.push(RouteNames.alternatives);
          } else if (index == 3) {
            context.push(RouteNames.about);
          } else if (index == 4) {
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
            label: 'Compare',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline_rounded),
            label: 'About',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar({
    required BuildContext context,
    required bool isDark,
    required ThemeProvider themeProvider,
    String? userInitials,
  }) {
    return Row(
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
          child: Text(
            'ScanEth AI',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 19.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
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
          onTap: () => context.push(
            userInitials != null ? RouteNames.profile : RouteNames.login,
          ),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  userInitials != null
                      ? Icons.account_circle_rounded
                      : Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 16.sp,
                ),
                5.wt,
                Text(
                  userInitials ?? 'Account',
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
    );
  }

  Widget _buildGlassActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20.sp),
            5.ht,
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
