import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/widgets/inputs/custom_text_field.dart';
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

class _ScannerScreenState extends State<ScannerScreen> with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  bool _isHandlingScan = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScannerProvider>().initScanner();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final provider = context.read<ScannerProvider>();

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _stopCameraSafely(provider);
    } else if (state == AppLifecycleState.resumed) {
      final isTopRoute = ModalRoute.of(context)?.isCurrent ?? false;
      if (isTopRoute &&
          !_isHandlingScan &&
          provider.selectedNavIndex == 0 &&
          provider.lastSearchQuery.isEmpty) {
        _startCameraSafely(provider);
      }
    }
  }

  Future<void> _stopCameraSafely(ScannerProvider provider) async {
    try {
      await provider.scannerController.stop();
    } catch (_) {}
  }

  Future<void> _startCameraSafely(ScannerProvider provider) async {
    try {
      await provider.scannerController.start();
    } catch (_) {}
  }

  Future<void> _onProductScanned(Product product) async {
    final provider = context.read<ScannerProvider>();
    context.read<AuthProvider>().recordScan(isBoycotted: product.isBoycotted);

    if (!mounted) return;
    await context.push(RouteNames.productDetails, extra: product);

    if (!mounted) return;
    _isHandlingScan = false;
    provider.resetScanner();
  }

  Future<void> _handleBarcodeLookup(ScannerProvider provider, String barcode) async {
    if (_isHandlingScan) return;
    final cleanCode = barcode.trim();
    if (cleanCode.isEmpty) return;

    _isHandlingScan = true;

    final product = await provider.onBarcodeDetected(cleanCode);
    if (!mounted) {
      _isHandlingScan = false;
      return;
    }

    if (product != null) {
      await _onProductScanned(product);
      return;
    }

    // Barcode not in global APIs yet -> allow instant local identification & save
    await _showLocalProductEntrySheet(
      provider: provider,
      initialBarcode: provider.notFoundBarcode ?? cleanCode,
      subtitle: provider.errorMessage,
    );

    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 500));
    _isHandlingScan = false;
    provider.resetScanner();
  }

  Future<void> _pickAndScanImage(ScannerProvider provider) async {
    if (_isHandlingScan) return;
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;

    final code = await provider.extractBarcodeFromImage(picked.path);
    if (!mounted) return;

    if (code != null && code.isNotEmpty) {
      await _handleBarcodeLookup(provider, code);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No barcode detected in the selected photo. Try a clearer shot or Enter Code.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _showManualBarcodeDialog(ScannerProvider provider) async {
    if (_isHandlingScan) return;
    final codeController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    await _stopCameraSafely(provider);
    if (!mounted) return;

    final enteredCode = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.qr_code_2_rounded, color: AppColors.primary),
            8.wt,
            Expanded(
              child: Text(
                'Enter Barcode Number',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
            ),
          ],
        ),
        content: CustomTextField(
          controller: codeController,
          hint: 'e.g. 8961003025014',
          prefixIcon: Icons.dialpad_rounded,
          keyboardType: TextInputType.number,
          borderRadius: 12,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, codeController.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Lookup'),
          ),
        ],
      ),
    );

    codeController.dispose();

    if (!mounted) return;
    if (enteredCode != null && enteredCode.isNotEmpty) {
      await _handleBarcodeLookup(provider, enteredCode);
    } else if (provider.selectedNavIndex == 0 && provider.lastSearchQuery.isEmpty) {
      await _startCameraSafely(provider);
    }
  }

  String _gs1RegionHint(String barcode) {
    if (barcode.startsWith('896')) return 'Pakistan (GS1 896)';
    if (barcode.startsWith('729')) return 'Israel Origin Prefix (GS1 729)';
    if (barcode.startsWith('629')) return 'UAE (GS1 629)';
    if (barcode.startsWith('628')) return 'Saudi Arabia (GS1 628)';
    if (barcode.startsWith('869')) return 'Turkey (GS1 869)';
    if (barcode.startsWith('890')) return 'India (GS1 890)';
    if (barcode.startsWith('50')) return 'United Kingdom (GS1 50)';
    return 'Global / Local SKU';
  }

  Future<void> _showLocalProductEntrySheet({
    required ScannerProvider provider,
    required String initialBarcode,
    String? subtitle,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nameController = TextEditingController();
    final brandController = TextEditingController();
    final ingredientsController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String selectedCategory = 'Biscuits';
    const categories = [
      'Biscuits',
      'Nimko',
      'Chips',
      'Beverages',
      'Dairy',
      'Tea',
      'Noodles',
      'Spices',
    ];
    final gs1Hint = _gs1RegionHint(initialBarcode);
    final is729 = initialBarcode.startsWith('729');

    final createdProduct = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42.w,
                          height: 4.h,
                          margin: EdgeInsets.only(bottom: 14.h),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white24 : Colors.black12,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(9.r),
                            decoration: BoxDecoration(
                              color: (is729 ? AppColors.boycott : AppColors.gold)
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              is729
                                  ? Icons.warning_amber_rounded
                                  : Icons.inventory_2_outlined,
                              color: is729 ? AppColors.boycott : AppColors.gold,
                              size: 22.sp,
                            ),
                          ),
                          12.wt,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Local / Unlisted Product',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? AppColors.darkText : AppColors.lightText,
                                  ),
                                ),
                                Text(
                                  '$initialBarcode • $gs1Hint',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: is729
                                        ? AppColors.boycott
                                        : AppColors.accentMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      10.ht,
                      Text(
                        subtitle ??
                            'Enter the product name, brand, and category to run boycott & safety analysis and save it for instant future scans.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          height: 1.4,
                          color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                        ),
                      ),
                      12.ht,
                      Text(
                        'Category',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkText : AppColors.lightText,
                        ),
                      ),
                      8.ht,
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: categories.map((cat) {
                          final selected = selectedCategory == cat;
                          return ChoiceChip(
                            label: Text(cat),
                            selected: selected,
                            selectedColor: AppColors.primary,
                            backgroundColor:
                                isDark ? const Color(0xFF1F2730) : const Color(0xFFF3F5F7),
                            labelStyle: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : (isDark ? AppColors.darkText : AppColors.lightText),
                            ),
                            onSelected: (_) {
                              setSheetState(() {
                                selectedCategory = cat;
                              });
                            },
                          );
                        }).toList(),
                      ),
                      12.ht,
                      CustomTextField(
                        controller: nameController,
                        title: 'Product Name',
                        hint: 'e.g. Special Mix Nimko / Sooper',
                        prefixIcon: Icons.shopping_bag_outlined,
                        borderRadius: 12,
                      ),
                      12.ht,
                      CustomTextField(
                        controller: brandController,
                        title: 'Brand / Company',
                        hint: 'e.g. Bake Parlor, Peek Freans, Bisconni',
                        prefixIcon: Icons.business_outlined,
                        borderRadius: 12,
                      ),
                      12.ht,
                      CustomTextField(
                        controller: ingredientsController,
                        title: 'Ingredients (Optional)',
                        hint: 'e.g. Wheat flour, Sugar, Palm oil',
                        prefixIcon: Icons.list_alt_rounded,
                        enableValidation: false,
                        borderRadius: 12,
                      ),
                      18.ht,
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          12.wt,
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                if (!formKey.currentState!.validate()) return;
                                final saved = await provider.saveCustomLocalProduct(
                                  barcode: initialBarcode,
                                  name: nameController.text,
                                  brand: brandController.text,
                                  category: selectedCategory,
                                  ingredientsText: ingredientsController.text,
                                );
                                if (ctx.mounted) {
                                  Navigator.pop(ctx, saved);
                                }
                              },
                              icon: Icon(Icons.verified_outlined, size: 18.sp),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Analyze & Save',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 12.h),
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
                ),
              ),
            ),
          ),
        ),
      ),
    );

    nameController.dispose();
    brandController.dispose();
    ingredientsController.dispose();

    if (createdProduct != null && mounted) {
      await _onProductScanned(createdProduct);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scannerProvider = context.watch<ScannerProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Column(
        children: [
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
                            color: isDark
                                ? AppColors.safe.withValues(alpha: 0.2)
                                : AppColors.safeLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sensors_rounded,
                                size: 12.sp,
                                color: isDark ? const Color(0xFF81C784) : AppColors.safe,
                              ),
                              4.wt,
                              Text(
                                'LIVE',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? const Color(0xFF81C784) : AppColors.primary,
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
                                'Looking up product & ethics...',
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
            _startCameraSafely(scannerProvider);
          } else {
            _stopCameraSafely(scannerProvider);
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
            if (_isHandlingScan) return;
            if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;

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
                      'Camera Unavailable',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    6.ht,
                    Text(
                      'Tap "Enter Code" below or search by brand name above.',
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
            onPickImage: () => _pickAndScanImage(provider),
            onManualEntry: () => _showManualBarcodeDialog(provider),
            onReset: () {
              _isHandlingScan = false;
              provider.resetScanner();
              _startCameraSafely(provider);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Scanner reset'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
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
            'Search millions of products by name or brand to inspect ingredient safety, boycott status, and Pakistani alternatives.',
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
                Icons.cookie_outlined,
                'Biscuits',
                'Biscuit',
                provider,
              ),
              _buildCategoryChip(
                Icons.rice_bowl_outlined,
                'Nimko',
                'Nimko',
                provider,
              ),
              _buildCategoryChip(
                Icons.local_cafe_outlined,
                'Dairy & Milk',
                'Milk',
                provider,
              ),
              _buildCategoryChip(
                Icons.emoji_food_beverage_outlined,
                'Teas',
                'Tea',
                provider,
              ),
              _buildCategoryChip(
                Icons.local_drink_outlined,
                'Beverages',
                'Cola',
                provider,
              ),
              _buildCategoryChip(
                Icons.bakery_dining_outlined,
                'Snacks',
                'Snacks',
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
    final badgeColor = product.isBoycotted
        ? (isDark ? const Color(0xFFFF8A80) : AppColors.boycott)
        : (isDark ? const Color(0xFF81C784) : AppColors.safe);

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
                    color: (product.isBoycotted ? AppColors.boycott : AppColors.safe)
                        .withValues(alpha: isDark ? 0.22 : 0.12),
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
                        color: badgeColor,
                      ),
                      4.wt,
                      Text(
                        product.isBoycotted ? 'Boycott Flag' : 'Safe Brand',
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          color: badgeColor,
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
