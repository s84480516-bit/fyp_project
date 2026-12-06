import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/widgets/buttons/app_back_button.dart';
import '../../../../core/widgets/loaders/custom_loader.dart';
import 'package:cleanarchitecturetemplate/features/product_scanner/domain/entities/product.dart';
import '../../domain/entities/alternative_product.dart';
import '../providers/recommendations_provider.dart';
import '../widgets/alternative_product_card.dart';
import '../widgets/comparison_modal.dart';

class _ComparisonShowcaseItem {
  final String category;
  final Product original;
  final AlternativeProduct alternative;

  const _ComparisonShowcaseItem({
    required this.category,
    required this.original,
    required this.alternative,
  });
}

class AlternativesScreen extends StatefulWidget {
  final Product? product;

  const AlternativesScreen({
    super.key,
    this.product,
  });

  @override
  State<AlternativesScreen> createState() => _AlternativesScreenState();
}

class _AlternativesScreenState extends State<AlternativesScreen> {
  String _selectedCategory = 'All';

  static const List<_ComparisonShowcaseItem> _showcaseComparisons = [
    _ComparisonShowcaseItem(
      category: 'Cocoa & Snacks',
      original: Product(
        id: '7613035345678',
        barcode: '7613035345678',
        name: 'Nesquik Chocolate Drink Mix',
        brand: 'Nestlé',
        imageUrl: '',
        quantity: '400 g',
        ingredientsText: 'Sugar, Cocoa powder, Soy lecithin, Palm oil derivatives',
        ecoScore: 'D',
        novaGroup: 4,
        nutriScore: 'D',
        ethicsScore: 2.3,
        isBoycotted: true,
      ),
      alternative: AlternativeProduct(
        id: 'alt_tonys_cocoa',
        name: 'Tony\'s Chocolonely 100% Slave-Free Cocoa',
        brand: 'Tony\'s Chocolonely',
        imageUrl: '',
        ethicsScore: 9.8,
        description:
            'Single-origin Fairtrade cocoa powder. 100% slave-free certified supply chain supporting cooperative farmers.',
        tagBadges: ['Boycott-Free', 'Sustainable Sourcing', 'No Palm Oil', 'Vegan'],
        comparisonMetric: 'Lower Sugar Content (-40% vs. original)',
        category: 'Cocoa & Snacks',
        priceEstimate: '€3.89',
        carbonFootprintReduction: -62.0,
        certifications: 'Fairtrade, B-Corp Certified',
      ),
    ),
    _ComparisonShowcaseItem(
      category: 'Beverages',
      original: Product(
        id: '5449000000996',
        barcode: '5449000000996',
        name: 'Coca-Cola Original Taste',
        brand: 'The Coca-Cola Company',
        imageUrl: '',
        quantity: '330 ml',
        ingredientsText: 'Carbonated water, High fructose corn syrup, Caramel color, Phosphoric acid',
        ecoScore: 'E',
        novaGroup: 4,
        nutriScore: 'E',
        ethicsScore: 2.1,
        isBoycotted: true,
      ),
      alternative: AlternativeProduct(
        id: 'alt_karma_cola',
        name: 'Karma Cola Organic & Fairtrade',
        brand: 'Karma Drinks',
        imageUrl: '',
        ethicsScore: 9.6,
        description:
            'Crafted with real cola nut harvested by Fairtrade farmers in Sierra Leone. Zero synthetic phosphoric acid.',
        tagBadges: ['Boycott-Free', 'Sustainable Sourcing', 'No Palm Oil', 'Vegan'],
        comparisonMetric: 'Zero Synthetic Phosphoric Acid (-100%)',
        category: 'Beverages',
        priceEstimate: '€1.99',
        carbonFootprintReduction: -58.0,
        certifications: 'Fairtrade, B-Corp, Recyclable Glass',
      ),
    ),
    _ComparisonShowcaseItem(
      category: 'Plant Milks',
      original: Product(
        id: '3033490004750',
        barcode: '3033490004750',
        name: 'Alpro Conventional Barista Oat',
        brand: 'Danone',
        imageUrl: '',
        quantity: '1 L',
        ingredientsText: 'Water, Oats, Sunflower oil, Dipotassium phosphate, Stabilizers',
        ecoScore: 'C',
        novaGroup: 4,
        nutriScore: 'B',
        ethicsScore: 4.5,
        isBoycotted: true,
      ),
      alternative: AlternativeProduct(
        id: 'alt_minor_figures',
        name: 'Minor Figures Organic Barista Oat',
        brand: 'Minor Figures',
        imageUrl: '',
        ethicsScore: 9.7,
        description:
            '100% certified organic oats crafted for baristas in carbon-neutral facilities with zero artificial stabilizers.',
        tagBadges: ['Boycott-Free', 'Sustainable Sourcing', 'No Palm Oil', 'Vegan'],
        comparisonMetric: 'Carbon Neutral Production (-68% CO2)',
        category: 'Plant Milks',
        priceEstimate: '€2.39',
        carbonFootprintReduction: -68.0,
        certifications: 'B-Corp Certified, Carbon Neutral',
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<RecommendationsProvider>().loadAlternatives(widget.product!);
      });
    }
  }

  void _showComparison(Product original, AlternativeProduct alternative) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ComparisonModal(
        originalProduct: original,
        alternative: alternative,
      ),
    );
  }

  void _showDetailsDialog(Product original, AlternativeProduct alternative) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.verified_rounded, color: AppColors.safe),
            8.wt,
            Expanded(
              child: Text(
                alternative.name,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Brand: ${alternative.brand}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                fontSize: 14.sp,
              ),
            ),
            8.ht,
            Text(
              alternative.description,
              style: TextStyle(fontSize: 13.sp, height: 1.4),
            ),
            12.ht,
            Text(
              'Certifications: ${alternative.certifications}',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
              ),
            ),
            8.ht,
            Text(
              'Carbon Footprint Reduction: ${alternative.carbonFootprintReduction.toStringAsFixed(0)}% vs conventional items',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.safe,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showComparison(original, alternative);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Compare'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (widget.product == null) {
      return _buildUnscannedComparisonShowcase(isDark);
    }

    final scannedProduct = widget.product!;
    final recProvider = context.watch<RecommendationsProvider>();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text(
          'Ethical Alternatives',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: recProvider.isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CustomLoader(color: AppColors.primary),
                  12.ht,
                  const Text('Finding certified ethical alternatives...'),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildOriginalProductSummaryCard(scannedProduct, isDark),
                      20.ht,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Recommended Ethical Upgrades',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkText : AppColors.lightText,
                              ),
                            ),
                          ),
                          8.wt,
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: AppColors.safeLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${recProvider.alternatives.length} verified',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.safe,
                              ),
                            ),
                          ),
                        ],
                      ),
                      12.ht,
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recProvider.alternatives.length,
                        itemBuilder: (context, index) {
                          final alt = recProvider.alternatives[index];
                          return AlternativeProductCard(
                            alternative: alt,
                            onViewDetails: () => _showDetailsDialog(scannedProduct, alt),
                            onCompare: () => _showComparison(scannedProduct, alt),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  /// Shown when user opens Alternatives directly before scanning a product
  Widget _buildUnscannedComparisonShowcase(bool isDark) {
    final categories = [
      {'label': 'All', 'icon': Icons.apps_rounded},
      {'label': 'Beverages', 'icon': Icons.local_drink_outlined},
      {'label': 'Cocoa & Snacks', 'icon': Icons.cookie_outlined},
      {'label': 'Plant Milks', 'icon': Icons.local_cafe_outlined},
    ];

    final filtered = _selectedCategory == 'All'
        ? _showcaseComparisons
        : _showcaseComparisons
            .where((item) => item.category == _selectedCategory)
            .toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text(
          'Ethical Comparisons',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Prompt card explaining how alternatives & comparisons work
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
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
                              color: AppColors.safeLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.compare_arrows_rounded,
                              color: AppColors.primary,
                              size: 22.sp,
                            ),
                          ),
                          12.wt,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'See How Ethical Swaps Compare',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? AppColors.darkText : AppColors.lightText,
                                  ),
                                ),
                                2.ht,
                                Text(
                                  'Browse popular side-by-side comparisons below, or scan a product for tailored alternatives.',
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
                      14.ht,
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => context.push(RouteNames.scanner),
                          icon: Icon(Icons.qr_code_scanner_rounded, size: 18.sp),
                          label: const Text(
                            'Scan a Product for Custom Alternatives',
                            style: TextStyle(fontWeight: FontWeight.bold),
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
                ),

                18.ht,

                // Category filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((cat) {
                      final label = cat['label'] as String;
                      final icon = cat['icon'] as IconData;
                      final isSelected = _selectedCategory == label;

                      return Padding(
                        padding: EdgeInsets.only(right: 8.w),
                        child: ChoiceChip(
                          avatar: Icon(
                            icon,
                            size: 16.sp,
                            color: isSelected ? Colors.white : AppColors.primary,
                          ),
                          label: Text(label),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
                          labelStyle: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : (isDark ? AppColors.darkText : AppColors.lightText),
                          ),
                          onSelected: (_) {
                            setState(() {
                              _selectedCategory = label;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                16.ht,

                // Side-by-side comparison showcase cards
                ...filtered.map((item) => _buildShowcaseComparisonCard(item, isDark)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShowcaseComparisonCard(_ComparisonShowcaseItem item, bool isDark) {
    final orig = item.original;
    final alt = item.alternative;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.category_outlined, size: 15.sp, color: AppColors.primary),
              6.wt,
              Expanded(
                child: Text(
                  item.category.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Text(
                alt.comparisonMetric,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.safe,
                ),
              ),
            ],
          ),

          12.ht,

          // Side-by-side box
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Conventional / Boycotted item
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF282020) : AppColors.boycottLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.boycott.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.flag_rounded, size: 13.sp, color: AppColors.boycott),
                            4.wt,
                            Expanded(
                              child: Text(
                                'CONVENTIONAL',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.boycott,
                                ),
                              ),
                            ),
                          ],
                        ),
                        6.ht,
                        Text(
                          orig.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                          ),
                        ),
                        2.ht,
                        Text(
                          orig.brand,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                          ),
                        ),
                        const Spacer(),
                        8.ht,
                        Text(
                          'Ethics: ${orig.ethicsScore.toStringAsFixed(1)}/10',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.boycott,
                          ),
                        ),
                        2.ht,
                        Text(
                          'Boycott Flagged',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.boycott,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: const BoxDecoration(
                        color: AppColors.safeLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),

                // Ethical Alternative
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1A281D) : AppColors.safeLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.safe.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.verified_rounded, size: 13.sp, color: AppColors.safe),
                            4.wt,
                            Expanded(
                              child: Text(
                                'ETHICAL SWAP',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.safe,
                                ),
                              ),
                            ),
                          ],
                        ),
                        6.ht,
                        Text(
                          alt.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                          ),
                        ),
                        2.ht,
                        Text(
                          alt.brand,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        8.ht,
                        Text(
                          'Ethics: ${alt.ethicsScore.toStringAsFixed(1)}/10',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColors.safe,
                          ),
                        ),
                        2.ht,
                        Text(
                          'Boycott-Free • ${alt.carbonFootprintReduction.toStringAsFixed(0)}% CO2',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.safe,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          14.ht,

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showDetailsDialog(orig, alt),
                  icon: Icon(Icons.info_outline_rounded, size: 16.sp, color: AppColors.primary),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'About Brand',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 11.h, horizontal: 6.w),
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              10.wt,
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showComparison(orig, alt),
                  icon: Icon(Icons.compare_arrows_rounded, size: 16.sp),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Full Comparison',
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

  Widget _buildOriginalProductSummaryCard(Product product, bool isDark) {
    final issues = <String>[];
    if (product.isBoycotted) {
      issues.add('Flagged on Corporate Boycott Watchlists');
    }
    if (product.novaGroup == 4) {
      issues.add('Ultra-Processed NOVA Group 4 Food');
    }
    if (product.ecoScore == 'D' || product.ecoScore == 'E') {
      issues.add('High Carbon Footprint & Packaging Waste');
    }
    if (issues.isEmpty) {
      issues.add('Conventional Supply Chain / Additives Present');
    }

    final score = product.ethicsScore;
    final scoreColor = score >= 7
        ? AppColors.safe
        : score >= 4
            ? AppColors.warning
            : AppColors.boycott;

    return Container(
      padding: EdgeInsets.all(16.r),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  'SCANNED ORIGINAL PRODUCT',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              8.wt,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: scoreColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: scoreColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  'Score: ${score.toStringAsFixed(1)}/10',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: scoreColor,
                  ),
                ),
              ),
            ],
          ),

          12.ht,

          Row(
            children: [
              Container(
                width: 55.w,
                height: 55.w,
                padding: EdgeInsets.all(4.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: product.imageUrl.isNotEmpty
                      ? Image.network(
                          product.imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.fastfood_outlined, color: Colors.grey),
                        )
                      : const Icon(Icons.fastfood_outlined, color: Colors.grey),
                ),
              ),
              12.wt,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                    ),
                    2.ht,
                    Text(
                      product.brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          12.ht,
          const Divider(height: 1),
          10.ht,

          Text(
            'Flagged Issues:',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
            ),
          ),
          6.ht,
          Column(
            children: issues.map((issue) {
              return Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Row(
                  children: [
                    Icon(
                      Icons.flag_rounded,
                      size: 14.sp,
                      color: AppColors.boycott,
                    ),
                    6.wt,
                    Expanded(
                      child: Text(
                        issue,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: isDark ? AppColors.darkText : AppColors.lightText,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
