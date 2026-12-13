import '../../../../core/services/dio/dio_client.dart';
import '../../../../core/services/dio/endpoints.dart';
import '../../../../core/services/firebase/firebase_service.dart';
import '../../../product_scanner/data/models/product_model.dart';
import 'package:cleanarchitecturetemplate/features/product_scanner/domain/entities/product.dart';
import '../models/alternative_product_model.dart';

abstract class RecommendationsDataSource {
  Future<List<AlternativeProductModel>> getAlternatives(Product product);
}

class RecommendationsDataSourceImpl implements RecommendationsDataSource {
  final FirebaseService _firebaseService;
  final DioClient _dioClient;

  RecommendationsDataSourceImpl(this._firebaseService, [DioClient? dioClient])
      : _dioClient = dioClient ?? DioClient();

  @override
  Future<List<AlternativeProductModel>> getAlternatives(Product product) async {
    // 1. Check Firebase Firestore collection 'product_alternatives' if initialized
    if (_firebaseService.isInitialized && _firebaseService.firestore != null) {
      try {
        if (product.categories.isNotEmpty) {
          final query = await _firebaseService.firestore!
              .collection('product_alternatives')
              .where('category', arrayContainsAny: product.categories)
              .limit(5)
              .get();

          if (query.docs.isNotEmpty) {
            return query.docs
                .map((d) => AlternativeProductModel.fromJson(d.data()))
                .toList();
          }
        }
      } catch (_) {}
    }

    // 2. Fetch live non-boycotted, higher-scoring alternatives in the same category from Open Food Facts API
    try {
      final liveAlternatives = await _fetchLiveAlternativesFromApi(product);
      if (liveAlternatives.isNotEmpty) {
        return liveAlternatives;
      }
    } catch (_) {
      // Fall back to curated offline list only if network/API fails
    }

    // 3. Offline fallback
    return _getCuratedAlternatives(product);
  }

  Future<List<AlternativeProductModel>> _fetchLiveAlternativesFromApi(Product product) async {
    final categoryTag = _resolveCategoryTag(product);

    final response = await _dioClient.request(
      method: 'GET',
      url: Endpoints.searchProductsV2,
      requiredAuth: false,
      queryParams: {
        'categories_tags_en': categoryTag,
        'sort_by': 'ecoscore_score',
        'page_size': 20,
        'fields':
            'code,product_name,product_name_en,generic_name,brands,brand_owner,'
            'image_front_url,image_url,ecoscore_grade,nutriscore_grade,nova_group,'
            'labels_tags,ingredients_analysis_tags,ingredients_text,categories_tags',
      },
    );

    if (response.statusCode != 200 || response.data == null) {
      return [];
    }

    final data = response.data is Map<String, dynamic>
        ? response.data as Map<String, dynamic>
        : Map<String, dynamic>.from(response.data as Map);

    final rawProducts = data['products'];
    if (rawProducts is! List) return [];

    final candidates = rawProducts
        .whereType<Map>()
        .map((raw) => ProductModel.fromJson(Map<String, dynamic>.from(raw)))
        .where((p) =>
            p.barcode != product.barcode &&
            !p.name.startsWith('Product (') &&
            p.brand != 'Independent Producer' &&
            !p.isBoycotted)
        .toList();

    // Sort highest ethics score first
    candidates.sort((a, b) => b.ethicsScore.compareTo(a.ethicsScore));

    final top = candidates.take(6).toList();
    if (top.isEmpty) return [];

    return top.map((alt) {
      final tags = <String>['Boycott-Free'];
      if (alt.labels.any((l) => l.toLowerCase().contains('organic') || l.toLowerCase().contains('bio'))) {
        tags.add('Organic');
      }
      if (alt.labels.any((l) => l.toLowerCase().contains('fair'))) {
        tags.add('Fairtrade');
      }
      if (alt.ingredientsAnalysisTags.any((t) => t == 'en:vegan') ||
          alt.labels.any((l) => l.toLowerCase().contains('vegan'))) {
        tags.add('Vegan');
      }
      if (alt.ingredientsAnalysisTags.any((t) => t == 'en:palm-oil-free')) {
        tags.add('No Palm Oil');
      }

      final scoreDiff = alt.ethicsScore - product.ethicsScore;
      final comparisonMetric = scoreDiff > 0.3
          ? '+${scoreDiff.toStringAsFixed(1)} Ethics Score • Eco ${alt.ecoScore}'
          : 'Eco-Score ${alt.ecoScore} • Boycott-Free';

      final desc = alt.ingredientsText.isNotEmpty
          ? 'Ingredients: ${alt.ingredientsText}'
          : 'Verified boycott-free product in ${alt.categories.isNotEmpty ? alt.categories.first : categoryTag.replaceAll('-', ' ')}.';

      final ecoReduction = alt.ecoScore == 'A'
          ? -62.0
          : alt.ecoScore == 'B'
              ? -45.0
              : -25.0;

      return AlternativeProductModel(
        id: alt.barcode,
        name: alt.name,
        brand: alt.brand,
        imageUrl: alt.imageUrl,
        ethicsScore: alt.ethicsScore,
        description: desc,
        tagBadges: tags,
        comparisonMetric: comparisonMetric,
        category: alt.categories.isNotEmpty ? alt.categories.first : categoryTag.replaceAll('-', ' '),
        priceEstimate: '',
        carbonFootprintReduction: ecoReduction,
        certifications: alt.labels.isNotEmpty
            ? alt.labels.take(3).join(', ')
            : 'Boycott-Free Independent Producer',
      );
    }).toList();
  }

  String _resolveCategoryTag(Product product) {
    // Prefer specific English category tag from Open Food Facts if available
    final enTags = product.categoryTags
        .where((t) => t.startsWith('en:'))
        .map((t) => t.replaceFirst('en:', '').trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (enTags.isNotEmpty) {
      return enTags.last;
    }

    if (product.categories.isNotEmpty) {
      return product.categories.last.toLowerCase().replaceAll(' ', '-');
    }

    final lower = '${product.name} ${product.brand}'.toLowerCase();
    if (lower.contains('chocolate') || lower.contains('cocoa') || lower.contains('nesquik')) {
      return 'cocoa-and-chocolate-powders';
    }
    if (lower.contains('cola') || lower.contains('soda') || lower.contains('fanta') || lower.contains('sprite')) {
      return 'sodas';
    }
    if (lower.contains('oat') || lower.contains('milk')) {
      return 'oat-milks';
    }
    if (lower.contains('tea')) {
      return 'teas';
    }
    if (lower.contains('coffee')) {
      return 'coffees';
    }
    if (lower.contains('chip') || lower.contains('crisp')) {
      return 'chips-and-fries';
    }
    if (lower.contains('biscuit') || lower.contains('cookie')) {
      return 'biscuits-and-cakes';
    }
    return 'plant-based-foods-and-beverages';
  }

  List<AlternativeProductModel> _getCuratedAlternatives(Product product) {
    final name = product.name.toLowerCase();
    final brand = product.brand.toLowerCase();

    if (name.contains('chocolate') || name.contains('nesquik') || brand.contains('nestle') || brand.contains('cadbury')) {
      return const [
        AlternativeProductModel(
          id: 'alt_tonys_cocoa',
          name: 'Tony\'s Chocolonely 100% Slave-Free Cocoa',
          brand: 'Tony\'s Chocolonely',
          imageUrl:
              'https://images.openfoodfacts.org/images/products/871/988/100/0034/front_en.12.400.jpg',
          ethicsScore: 9.8,
          description:
              'Single-origin Fairtrade cocoa powder. 100% slave-free certified supply chain supporting West African cooperative farmers.',
          tagBadges: ['Boycott-Free', 'Sustainable Sourcing', 'No Palm Oil'],
          comparisonMetric: 'Lower Sugar Content (-40% vs. original)',
          category: 'Cocoa & Breakfast',
          priceEstimate: '€3.89',
          carbonFootprintReduction: -62.0,
          certifications: 'Fairtrade, B-Corp Certified',
        ),
        AlternativeProductModel(
          id: 'alt_clipper_hot_choc',
          name: 'Clipper Fairtrade Organic Velvet Hot Cocoa',
          brand: 'Clipper Teas & Cocoa',
          imageUrl:
              'https://images.openfoodfacts.org/images/products/501/002/900/1008/front_en.8.400.jpg',
          ethicsScore: 9.2,
          description:
              'Velvety chocolate blend crafted with unrefined raw organic cane sugar and sustainably harvested beans.',
          tagBadges: ['Boycott-Free', 'Fairtrade', 'No Palm Oil'],
          comparisonMetric: 'Higher Cocoa Purity (+60% vs. original)',
          category: 'Hot Beverages',
          priceEstimate: '€3.49',
          carbonFootprintReduction: -50.0,
          certifications: 'Fairtrade, Plastic-Free Packaging',
        ),
      ];
    }

    if (name.contains('cola') || name.contains('soda') || brand.contains('coca-cola') || brand.contains('pepsi')) {
      return const [
        AlternativeProductModel(
          id: 'alt_karma_cola',
          name: 'Karma Cola Organic & Fairtrade',
          brand: 'Karma Drinks',
          imageUrl:
              'https://images.openfoodfacts.org/images/products/942/190/328/1018/front_en.10.400.jpg',
          ethicsScore: 9.6,
          description:
              'Original recipe brewed with real cola nut hand-harvested by farmers in Boma, Sierra Leone.',
          tagBadges: ['Boycott-Free', 'Fairtrade', 'Vegan'],
          comparisonMetric: 'Zero Synthetic Phosphoric Acid (-100%)',
          category: 'Artisan Beverages',
          priceEstimate: '€1.99',
          carbonFootprintReduction: -58.0,
          certifications: 'Fairtrade, B-Corp, 100% Recyclable Glass',
        ),
        AlternativeProductModel(
          id: 'alt_whole_earth_sparkling',
          name: 'Whole Earth Organic Sparkling Ginger & Lemon',
          brand: 'Whole Earth Foods',
          imageUrl:
              'https://images.openfoodfacts.org/images/products/501/183/510/2436/front_en.15.400.jpg',
          ethicsScore: 9.3,
          description:
              'Sparkling refreshment sweetened exclusively with organic agave and apple juice.',
          tagBadges: ['Boycott-Free', 'Organic', 'Vegan'],
          comparisonMetric: 'Lower Sugar Content (-40% vs. original)',
          category: 'Natural Sodas',
          priceEstimate: '€1.79',
          carbonFootprintReduction: -52.0,
          certifications: 'EU Organic, Vegan Society',
        ),
      ];
    }

    return const [
      AlternativeProductModel(
        id: 'alt_minor_figures',
        name: 'Minor Figures Organic Barista Oat',
        brand: 'Minor Figures',
        imageUrl:
            'https://images.openfoodfacts.org/images/products/506/058/289/0014/front_en.23.400.jpg',
        ethicsScore: 9.7,
        description:
            'Crafted specifically for coffee by baristas using 100% certified organic oats in climate-neutral operations.',
        tagBadges: ['Boycott-Free', 'Carbon Neutral', 'Vegan'],
        comparisonMetric: 'Lower Sugar Content (-40% vs. original)',
        category: 'Plant Milks',
        priceEstimate: '€2.39',
        carbonFootprintReduction: -68.0,
        certifications: 'B-Corp Certified, Carbon Neutral',
      ),
      AlternativeProductModel(
        id: 'alt_rude_health',
        name: 'Rude Health Organic Barista Oat & Almond',
        brand: 'Rude Health',
        imageUrl:
            'https://images.openfoodfacts.org/images/products/506/012/028/0118/front_en.30.400.jpg',
        ethicsScore: 9.4,
        description:
            'Pure ingredients only: spring water, organic gluten-free oats, and cold-pressed sunflower oil.',
        tagBadges: ['Boycott-Free', 'Organic', 'No Palm Oil'],
        comparisonMetric: 'Zero Added Phosphates (-100% additives)',
        category: 'Organic Dairy Alternatives',
        priceEstimate: '€2.69',
        carbonFootprintReduction: -60.0,
        certifications: 'Soil Association Organic, B-Corp',
      ),
    ];
  }
}
