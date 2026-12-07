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
  final String benefitTag;
  final Product original;
  final AlternativeProduct alternative;

  const _ComparisonShowcaseItem({
    required this.category,
    required this.benefitTag,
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
      benefitTag: '-40% Sugar • Fairtrade',
      original: Product(
        id: '7613035345678',
        barcode: '7613035345678',
        name: 'Nesquik Drink Mix',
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
        name: 'Tony\'s 100% Slave-Free Cocoa',
        brand: 'Tony\'s Chocolonely',
        imageUrl: '',
        ethicsScore: 9.8,
        description:
            'Single-origin Fairtrade cocoa powder from verified slave-free farming cooperatives.',
        tagBadges: ['Boycott-Free', 'Fairtrade', 'No Palm Oil'],
        comparisonMetric: 'Lower Sugar Content (-40% vs. original)',
        category: 'Cocoa & Snacks',
        priceEstimate: '€3.89',
        carbonFootprintReduction: -62.0,
        certifications: 'Fairtrade, B-Corp Certified',
      ),
    ),
    _ComparisonShowcaseItem(
      category: 'Beverages',
      benefitTag: 'Zero Phosphates • -58% CO2',
      original: Product(
        id: '5449000000996',
        barcode: '5449000000996',
        name: 'Coca-Cola Original',
        brand: 'Coca-Cola',
        imageUrl: '',
        quantity: '330 ml',
        ingredientsText: 'Carbonated water, High fructose corn syrup, Phosphoric acid',
        ecoScore: 'E',
        novaGroup: 4,
        nutriScore: 'E',
        ethicsScore: 2.1,
        isBoycotted: true,
      ),
      alternative: AlternativeProduct(
        id: 'alt_karma_cola',
        name: 'Karma Cola Organic',
        brand: 'Karma Drinks',
        imageUrl: '',
        ethicsScore: 9.6,
        description:
            'Crafted with real cola nut harvested by Fairtrade growers in Sierra Leone.',
        tagBadges: ['Boycott-Free', 'Organic', 'B-Corp'],
        comparisonMetric: 'Zero Synthetic Phosphoric Acid (-100%)',
        category: 'Beverages',
        priceEstimate: '€1.99',
        carbonFootprintReduction: -58.0,
        certifications: 'Fairtrade, B-Corp, Recyclable Glass',
      ),
    ),
    _ComparisonShowcaseItem(
      category: 'Plant Milks',
      benefitTag: 'Carbon Neutral • -68% CO2',
      original: Product(
        id: '3033490004750',
        barcode: '3033490004750',
        name: 'Alpro Barista Oat',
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
        name: 'Minor Figures Barista Oat',
        brand: 'Minor Figures',
        imageUrl: '',
        ethicsScore: 9.7,
        description:
            'Certified organic oats crafted for coffee in carbon-neutral facilities.',
        tagBadges: ['Boycott-Free', 'Carbon Neutral', 'Vegan'],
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
              alternative.brand,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.accentMedium,
                fontSize: 13.sp,
              ),
            ),
            10.ht,
            Text(
              alternative.description,
              style: TextStyle(fontSize: 13.sp, height: 1.45),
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
              'Carbon Reduction: ${alternative.carbonFootprintReduction.toStringAsFixed(0)}% vs. conventional',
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
                  const Text('Finding verified alternatives...'),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(18.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCompactOriginalBar(scannedProduct, isDark),
                      22.ht,
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Recommended Swaps',
                              style: TextStyle(
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.darkText : AppColors.lightText,
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF232C36) : AppColors.accentLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${recProvider.alternatives.length} verified',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkText : AppColors.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      14.ht,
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

  /// Minimal, airy comparison guide when opened before scanning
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
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Calm, clean banner CTA
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(18.r),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF18222E) : AppColors.accentLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Compare Before You Buy',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : AppColors.accent,
                              ),
                            ),
                            4.ht,
                            Text(
                              'Preview popular swaps below or scan any barcode.',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: isDark ? Colors.white70 : AppColors.lightSubText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      12.wt,
                      ElevatedButton.icon(
                        onPressed: () => context.push(RouteNames.scanner),
                        icon: Icon(Icons.qr_code_scanner_rounded, size: 17.sp),
                        label: const Text(
                          'Scan',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                18.ht,

                // Clean Category Selector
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
                            size: 15.sp,
                            color: isSelected
                                ? Colors.white
                                : (isDark ? AppColors.darkSubText : AppColors.accentMedium),
                          ),
                          label: Text(label),
                          selected: isSelected,
                          selectedColor: AppColors.accent,
                          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.accent
                                : (isDark ? AppColors.darkBorder : AppColors.border),
                          ),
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

                18.ht,

                // Spacious, Minimal Comparison Cards
                ...filtered.map((item) => _buildMinimalComparisonCard(item, isDark)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMinimalComparisonCard(_ComparisonShowcaseItem item, bool isDark) {
    final orig = item.original;
    final alt = item.alternative;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quiet Category + Single Warm Gold Highlight Pill
          Row(
            children: [
              Expanded(
                child: Text(
                  item.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentMedium,
                  ),
                ),
              ),
              8.wt,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.gold.withValues(alpha: 0.2)
                      : AppColors.goldLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.benefitTag,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFFFCD34D) : AppColors.gold,
                  ),
                ),
              ),
            ],
          ),

          14.ht,

          // Clean 2-column comparison (Airy, no cramped borders)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      orig.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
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
                        fontSize: 12.sp,
                        color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                      ),
                    ),
                    8.ht,
                    Row(
                      children: [
                        Icon(Icons.flag_rounded, size: 13.sp, color: AppColors.boycott),
                        4.wt,
                        Text(
                          '${orig.ethicsScore.toStringAsFixed(1)} / 10',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.boycott,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Container(
                  padding: EdgeInsets.all(7.r),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF232C36) : AppColors.accentLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16.sp,
                    color: isDark ? Colors.white : AppColors.accent,
                  ),
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alt.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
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
                        fontSize: 12.sp,
                        color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                      ),
                    ),
                    8.ht,
                    Row(
                      children: [
                        Icon(Icons.verified_rounded, size: 13.sp, color: AppColors.safe),
                        4.wt,
                        Text(
                          '${alt.ethicsScore.toStringAsFixed(1)} / 10',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.safe,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          16.ht,

          // Single clean action button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showComparison(orig, alt),
              icon: Icon(Icons.compare_arrows_rounded, size: 17.sp),
              label: const Text(
                'Compare Details',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark ? Colors.white : AppColors.accent,
                side: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
                padding: EdgeInsets.symmetric(vertical: 11.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactOriginalBar(Product product, bool isDark) {
    final score = product.ethicsScore;
    final scoreColor = score >= 7
        ? AppColors.safe
        : score >= 4
            ? AppColors.gold
            : AppColors.boycott;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            padding: EdgeInsets.all(4.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.black12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: product.imageUrl.isNotEmpty
                  ? Image.network(
                      product.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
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
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                2.ht,
                Text(
                  product.isBoycotted
                      ? '${product.brand} • Boycott Listed'
                      : product.brand,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: product.isBoycotted
                        ? AppColors.boycott
                        : (isDark ? AppColors.darkSubText : AppColors.lightSubText),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          8.wt,
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: scoreColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${score.toStringAsFixed(1)}/10',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
                color: scoreColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
