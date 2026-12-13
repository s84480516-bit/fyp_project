import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/widgets/inputs/search_field.dart';
import '../../../../core/widgets/loaders/custom_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/profile_view.dart';
import '../providers/scanner_provider.dart';
import '../widgets/scan_bottom_sheet.dart';
import '../widgets/scanner_overlay.dart';
import '../../domain/entities/product.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScannerProvider>().initScanner();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onProductScanned(Product product) {
    context.read<AuthProvider>().recordScan(isBoycotted: product.isBoycotted);
    context.push(RouteNames.productDetails, extra: product);
  }

  void _handleBarcodeLookup(ScannerProvider provider, String barcode) {
    provider.onBarcodeDetected(barcode).then((product) {
      if (!mounted) return;
      if (product != null) {
        _onProductScanned(product);
      } else {
        final msg = provider.errorMessage ?? 'Product not found in Open Food Facts.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.boycott,
            duration: const Duration(seconds: 3),
          ),
        );
        provider.resetScanner();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scannerProvider = context.watch<ScannerProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Column(
        children: [
          // Flexible Top Header & Search Bar (no fixed PreferredSize height overflow)
          Container(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            size: 22.sp,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(RouteNames.home);
                            }
                          },
                          tooltip: 'Back to Home',
                        ),
                        10.wt,
                        Container(
                          padding: EdgeInsets.all(6.r),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.eco_rounded,
                            color: AppColors.primary,
                            size: 19.sp,
                          ),
                        ),
                        8.wt,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'ScanEth',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? AppColors.darkText : AppColors.lightText,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                  4.wt,
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'AI',
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.bold,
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
                                  color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        8.wt,
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: AppColors.safeLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.sensors_rounded, size: 12.sp, color: AppColors.safe),
                              4.wt,
                              Text(
                                'LIVE',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    10.ht,
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF282828) : const Color(0xFFF1F1F1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.border,
                        ),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: SearchTextField(
                        controller: _searchController,
                        hint: 'Search product by name or brand...',
                        onChanged: (val) {
                          scannerProvider.searchProducts(val);
                        },
                        onClear: () {
                          _searchController.clear();
                          scannerProvider.clearSearch();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Main Content Area
          Expanded(
            child: Stack(
              children: [
                if (scannerProvider.lastSearchQuery.isNotEmpty ||
                    scannerProvider.searchResults.isNotEmpty ||
                    scannerProvider.isSearching)
                  _buildSearchResults(scannerProvider, isDark)
                else if (scannerProvider.selectedNavIndex == 1)
                  _buildSearchTabView(scannerProvider, isDark)
                else if (scannerProvider.selectedNavIndex == 2)
                  _buildHistoryTabView(scannerProvider, isDark)
                else if (scannerProvider.selectedNavIndex == 3)
                  const ProfileView()
                else
                  _buildCameraViewfinder(scannerProvider),

                if (scannerProvider.status == ScannerStatus.loading)
                  Container(
                    color: Colors.black54,
                    child: Center(
                      child: Card(
                        color: isDark ? AppColors.darkSurface : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CustomLoader(color: AppColors.primary),
                              16.ht,
                              Text(
                                'Analyzing ingredients & ethics...',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.sp,
                                  color: isDark ? AppColors.darkText : AppColors.lightText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: scannerProvider.selectedNavIndex,
        onTap: (index) {
          scannerProvider.setNavIndex(index);
          if (index == 0) {
            scannerProvider.resetScanner();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner_rounded),
            label: 'Scanner',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildCameraViewfinder(ScannerProvider provider) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: provider.scannerController,
          onDetect: (capture) {
            final barcodes = capture.barcodes;
            for (final barcode in barcodes) {
              final rawValue = barcode.rawValue;
              if (rawValue != null && rawValue.isNotEmpty) {
                _handleBarcodeLookup(provider, rawValue);
                break;
              }
            }
          },
          errorBuilder: (context, error) {
            return Container(
              color: const Color(0xFF1E231F),
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.camera_alt_outlined,
                      size: 46.sp,
                      color: AppColors.secondary,
                    ),
                    12.ht,
                    Text(
                      'Live Camera Ready',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    6.ht,
                    Text(
                      'Use demo chips below or scan with device camera',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const ScannerOverlay(
          scanWindowWidth: 250,
          scanWindowHeight: 250,
          borderRadius: 24,
        ),

        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ScanBottomSheet(
            isTorchOn: provider.isTorchOn,
            onToggleTorch: () => provider.toggleTorch(),
            onCancel: () {
              provider.resetScanner();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Scanner reset'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            onQuickScan: (code) => _handleBarcodeLookup(provider, code),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(ScannerProvider provider, bool isDark) {
    if (provider.isSearching) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CustomLoader(color: AppColors.primary),
            12.ht,
            Text(
              'Searching live Open Food Facts...',
              style: TextStyle(
                fontSize: 14.sp,
                color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
              ),
            ),
          ],
        ),
      );
    }

    if (provider.searchResults.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off_rounded, size: 52.sp, color: Colors.grey),
              12.ht,
              Text(
                'No matching products found',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
              6.ht,
              Text(
                'Try another brand or product name, or scan the barcode directly.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      itemCount: provider.searchResults.length,
      itemBuilder: (context, index) {
        final product = provider.searchResults[index];
        return _buildProductListTile(product, isDark);
      },
    );
  }

  Widget _buildSearchTabView(ScannerProvider provider, bool isDark) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Explore Ethical Database',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          8.ht,
          Text(
            'Over 3 million products categorized by ingredient safety, boycott compliance, and ecological footprint.',
            style: TextStyle(
              fontSize: 13.sp,
              color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
            ),
          ),
          20.ht,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              _buildCategoryChip(
                Icons.local_cafe_outlined,
                'Plant Milks',
                'Oat milk',
                provider,
              ),
              _buildCategoryChip(
                Icons.cookie_outlined,
                'Fairtrade Cocoa',
                'Chocolate',
                provider,
              ),
              _buildCategoryChip(
                Icons.emoji_food_beverage_outlined,
                'Organic Teas',
                'Tea',
                provider,
              ),
              _buildCategoryChip(
                Icons.local_drink_outlined,
                'Natural Drinks',
                'Juice',
                provider,
              ),
              _buildCategoryChip(
                Icons.bakery_dining_outlined,
                'Artisan Breads',
                'Sourdough',
                provider,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    IconData icon,
    String title,
    String query,
    ScannerProvider provider,
  ) {
    return ActionChip(
      avatar: Icon(icon, size: 16.sp, color: AppColors.primary),
      label: Text(title),
      onPressed: () {
        _searchController.text = query;
        provider.searchProducts(query);
      },
      backgroundColor: AppColors.primary.withValues(alpha: 0.08),
      side: const BorderSide(color: AppColors.primary, width: 0.8),
    );
  }

  Widget _buildHistoryTabView(ScannerProvider provider, bool isDark) {
    if (provider.recentScans.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history_rounded, size: 58.sp, color: Colors.grey),
              12.ht,
              Text(
                'No scan history yet',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
              6.ht,
              Text(
                'Your recently scanned products will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      itemCount: provider.recentScans.length,
      itemBuilder: (context, index) {
        final product = provider.recentScans[index];
        return _buildProductListTile(product, isDark);
      },
    );
  }

  Widget _buildProductListTile(Product product, bool isDark) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: ListTile(
        contentPadding: EdgeInsets.all(12.r),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 50.w,
            height: 50.w,
            color: Colors.grey.shade200,
            child: product.imageUrl.isNotEmpty
                ? Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.fastfood_outlined, color: Colors.grey),
                  )
                : const Icon(Icons.fastfood_outlined, color: Colors.grey),
          ),
        ),
        title: Text(
          product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15.sp,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            4.ht,
            Text(
              product.brand,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
              ),
            ),
            6.ht,
            Wrap(
              spacing: 8.w,
              runSpacing: 4.h,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: product.isBoycotted
                        ? AppColors.boycottLight
                        : AppColors.safeLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        product.isBoycotted
                            ? Icons.flag_rounded
                            : Icons.verified_rounded,
                        size: 11.sp,
                        color: product.isBoycotted
                            ? AppColors.boycott
                            : AppColors.safe,
                      ),
                      4.wt,
                      Text(
                        product.isBoycotted ? 'Boycott Flag' : 'Safe Brand',
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          color: product.isBoycotted
                              ? AppColors.boycott
                              : AppColors.safe,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Eco: ${product.ecoScore}',
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 24.sp),
        onTap: () => _onProductScanned(product),
      ),
    );
  }
}
