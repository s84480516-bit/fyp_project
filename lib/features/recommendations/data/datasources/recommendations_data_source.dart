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

    // 2. Fetch live English-language, Pakistan-available alternatives from Open Food Facts
    final results = <AlternativeProductModel>[];
    try {
      final liveAlternatives = await _fetchLivePakistanEnglishAlternatives(product);
      results.addAll(liveAlternatives);
    } catch (_) {}

    // 3. Top up with verified Pakistan-available English alternatives for the same category
    final localPakistani = _getPakistanAlternatives(product);
    for (final alt in localPakistani) {
      final exists = results.any(
        (r) => r.name.toLowerCase() == alt.name.toLowerCase(),
      );
      if (!exists && results.length < 6) {
        results.add(alt);
      }
    }

    return results;
  }

  Future<List<AlternativeProductModel>> _fetchLivePakistanEnglishAlternatives(
    Product product,
  ) async {
    final categoryTag = _resolveCategoryTag(product);

    final response = await _dioClient.request(
      method: 'GET',
      url: Endpoints.searchProductsV2,
      requiredAuth: false,
      queryParams: {
        'categories_tags_en': categoryTag,
        'countries_tags_en': 'pakistan',
        'lc': 'en',
        'sort_by': 'unique_scans_n',
        'page_size': 25,
        'fields':
            'code,product_name_en,product_name,generic_name_en,brands,brand_owner,'
            'image_front_url,image_url,ecoscore_grade,nutriscore_grade,nova_group,'
            'labels_tags,ingredients_analysis_tags,ingredients_text_en,'
            'ingredients_text,categories_tags,countries_tags,lang',
      },
      receiveTimeout: const Duration(seconds: 7),
    );

    if (response.statusCode != 200 || response.data == null) {
      return [];
    }

    final data = response.data is Map<String, dynamic>
        ? response.data as Map<String, dynamic>
        : Map<String, dynamic>.from(response.data as Map);

    final rawProducts = data['products'];
    if (rawProducts is! List) return [];

    final parsed = <AlternativeProductModel>[];

    for (final raw in rawProducts.whereType<Map>()) {
      final map = Map<String, dynamic>.from(raw);
      final englishName = _extractEnglishName(map);
      if (englishName == null) continue;

      final model = ProductModel.fromJson({
        ...map,
        'product_name': englishName,
      });

      if (model.barcode == product.barcode) continue;
      if (model.brand == 'Independent Producer' || model.isBoycotted) continue;
      if (!_isLikelyEnglishText(model.brand)) continue;

      final tags = <String>['Boycott-Free', 'Available in Pakistan'];
      if (model.labels.any((l) => l.toLowerCase().contains('halal'))) {
        tags.add('Halal');
      }
      if (model.labels.any((l) => l.toLowerCase().contains('organic'))) {
        tags.add('Organic');
      }
      if (model.ingredientsAnalysisTags.any((t) => t == 'en:palm-oil-free')) {
        tags.add('No Palm Oil');
      }

      final scoreDiff = model.ethicsScore - product.ethicsScore;
      final comparisonMetric = scoreDiff > 0.3
          ? '+${scoreDiff.toStringAsFixed(1)} Ethics Score • Available in Pakistan'
          : 'Boycott-Free • Available in Pakistan';

      final rawIngEn = map['ingredients_text_en']?.toString().trim() ?? '';
      final rawIng = rawIngEn.isNotEmpty
          ? rawIngEn
          : (_isLikelyEnglishText(model.ingredientsText) ? model.ingredientsText : '');

      final desc = rawIng.isNotEmpty
          ? 'Ingredients: $rawIng'
          : 'Verified boycott-free alternative available in Pakistan (${model.categories.isNotEmpty ? model.categories.first : categoryTag.replaceAll('-', ' ')}).';

      final ecoReduction = model.ecoScore == 'A'
          ? -55.0
          : model.ecoScore == 'B'
              ? -40.0
              : -25.0;

      parsed.add(
        AlternativeProductModel(
          id: model.barcode,
          name: englishName,
          brand: model.brand,
          imageUrl: model.imageUrl,
          ethicsScore: model.ethicsScore,
          description: desc,
          tagBadges: tags,
          comparisonMetric: comparisonMetric,
          category: model.categories.isNotEmpty
              ? model.categories.first
              : categoryTag.replaceAll('-', ' '),
          priceEstimate: '',
          carbonFootprintReduction: ecoReduction,
          certifications: model.labels.isNotEmpty
              ? model.labels.take(3).join(', ')
              : 'Available in Pakistan • Boycott-Free',
        ),
      );
    }

    parsed.sort((a, b) => b.ethicsScore.compareTo(a.ethicsScore));
    return parsed.take(4).toList();
  }

  String? _extractEnglishName(Map<String, dynamic> map) {
    final en = map['product_name_en']?.toString().trim() ?? '';
    if (en.isNotEmpty && _isLikelyEnglishText(en)) return en;

    final genericEn = map['generic_name_en']?.toString().trim() ?? '';
    if (genericEn.isNotEmpty && _isLikelyEnglishText(genericEn)) return genericEn;

    final lang = map['lang']?.toString().toLowerCase() ?? '';
    final primary = map['product_name']?.toString().trim() ?? '';
    if (primary.isEmpty) return null;

    if ((lang == 'en' || lang.isEmpty) && _isLikelyEnglishText(primary)) {
      return primary;
    }
    return null;
  }

  bool _isLikelyEnglishText(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    // Reject non-Latin scripts (Arabic/Urdu/Cyrillic/CJK/etc.)
    final hasNonLatinScript = RegExp(r'[\u0600-\u06FF\u0400-\u04FF\u4E00-\u9FFF\u3040-\u30FF]').hasMatch(trimmed);
    if (hasNonLatinScript) return false;

    // Reject common French/German/Spanish/Portuguese food phrases when product_name_en is missing
    final lower = ' ${trimmed.toLowerCase()} ';
    const nonEnglishMarkers = [
      ' lait ',
      ' d\'avoine ',
      ' chocolat ',
      ' boisson ',
      ' sans sucre ',
      ' sucre ',
      ' beurre ',
      ' fromage ',
      ' farine ',
      ' huile ',
      ' biscuits au ',
      ' aux noisettes ',
      ' avec ',
      ' pour ',
      ' schokolade ',
      ' milch ',
      ' hafer ',
      ' zucker ',
      ' getränk ',
      ' leche ',
      ' con leche ',
      ' bebida ',
      ' galletas ',
      ' azúcar ',
      ' sin azúcar ',
      ' açúcar ',
    ];
    if (nonEnglishMarkers.any((m) => lower.contains(m))) {
      return false;
    }

    // Reject French/Spanish/German diacritics common in non-English product names
    if (RegExp(r'[àâçéèêëîïôùûüÿñßäö]').hasMatch(lower)) {
      return false;
    }

    return true;
  }

  String _resolveCategoryTag(Product product) {
    final enTags = product.categoryTags
        .where((t) => t.startsWith('en:'))
        .map((t) => t.replaceFirst('en:', '').trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (enTags.isNotEmpty) {
      return enTags.last;
    }

    final lower = '${product.name} ${product.brand} ${product.categories.join(' ')}'.toLowerCase();
    if (lower.contains('chocolate') || lower.contains('cocoa') || lower.contains('nesquik')) {
      return 'chocolates';
    }
    if (lower.contains('cola') || lower.contains('soda') || lower.contains('drink') || lower.contains('beverage')) {
      return 'sodas';
    }
    if (lower.contains('oat') || lower.contains('milk') || lower.contains('dairy')) {
      return 'milks';
    }
    if (lower.contains('tea')) {
      return 'teas';
    }
    if (lower.contains('coffee')) {
      return 'coffees';
    }
    if (lower.contains('chip') || lower.contains('crisp') || lower.contains('snack')) {
      return 'snacks';
    }
    if (lower.contains('biscuit') || lower.contains('cookie') || lower.contains('donut') || lower.contains('cake')) {
      return 'biscuits-and-cakes';
    }
    return 'snacks';
  }

  List<AlternativeProductModel> _getPakistanAlternatives(Product product) {
    final lower = '${product.name} ${product.brand} ${product.categories.join(' ')}'.toLowerCase();

    // Soft Drinks / Colas / Sodas
    if (lower.contains('cola') ||
        lower.contains('soda') ||
        lower.contains('pepsi') ||
        lower.contains('coke') ||
        lower.contains('sprite') ||
        lower.contains('fanta') ||
        lower.contains('7up')) {
      return const [
        AlternativeProductModel(
          id: 'pk_cola_next',
          name: 'Cola Next',
          brand: 'Mezan Group (Pakistan)',
          imageUrl: '',
          ethicsScore: 8.9,
          description:
              'Locally produced Pakistani cola alternative widely available across supermarkets and kiryana stores nationwide.',
          tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
          comparisonMetric: '100% Local Pakistani Alternative',
          category: 'Beverages',
          priceEstimate: 'PKR 100',
          carbonFootprintReduction: -35.0,
          certifications: 'Halal Certified, Made in Pakistan',
        ),
        AlternativeProductModel(
          id: 'pk_pakola',
          name: 'Pakola Ice Cream Soda',
          brand: 'Mehran Bottlers (Pakistan)',
          imageUrl: '',
          ethicsScore: 9.0,
          description:
              'Iconic Pakistani beverage crafted in Karachi since 1950. Independent local brand free from boycott lists.',
          tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
          comparisonMetric: 'Boycott-Free Pakistani Classic',
          category: 'Beverages',
          priceEstimate: 'PKR 90',
          carbonFootprintReduction: -40.0,
          certifications: 'Halal Certified, Made in Pakistan',
        ),
        AlternativeProductModel(
          id: 'pk_gourmet_cola',
          name: 'Gourmet Cola',
          brand: 'Gourmet Foods (Pakistan)',
          imageUrl: '',
          ethicsScore: 8.7,
          description:
              'Pakistani carbonated cola available across Punjab and major cities nationwide.',
          tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
          comparisonMetric: 'Independent Local Brand',
          category: 'Beverages',
          priceEstimate: 'PKR 90',
          carbonFootprintReduction: -32.0,
          certifications: 'PSQCA & Halal Certified',
        ),
      ];
    }

    // Biscuits, Donuts, Chocolates & Confectionery
    if (lower.contains('chocolate') ||
        lower.contains('cocoa') ||
        lower.contains('nesquik') ||
        lower.contains('biscuit') ||
        lower.contains('cookie') ||
        lower.contains('donut') ||
        lower.contains('cake') ||
        lower.contains('wafer')) {
      return const [
        AlternativeProductModel(
          id: 'pk_peek_freans',
          name: 'Peek Freans Sooper & Gluco',
          brand: 'English Biscuit Manufacturers (Pakistan)',
          imageUrl: '',
          ethicsScore: 8.8,
          description:
              'Baked in Pakistan by EBM with Halal certification and zero ties to boycott registries.',
          tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
          comparisonMetric: 'Trusted Pakistani Bakery Brand',
          category: 'Biscuits & Snacks',
          priceEstimate: 'PKR 50',
          carbonFootprintReduction: -30.0,
          certifications: 'ISO & Halal Certified, Made in Pakistan',
        ),
        AlternativeProductModel(
          id: 'pk_bisconni_choco',
          name: 'Bisconni Cocomo & Chocolate Chip',
          brand: 'Ismail Industries (Pakistan)',
          imageUrl: '',
          ethicsScore: 8.7,
          description:
              'Popular Pakistani chocolate biscuits and wafer snacks available in stores nationwide.',
          tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
          comparisonMetric: 'Local Pakistani Confectionery',
          category: 'Biscuits & Snacks',
          priceEstimate: 'PKR 50',
          carbonFootprintReduction: -28.0,
          certifications: 'Halal Certified, Made in Pakistan',
        ),
        AlternativeProductModel(
          id: 'pk_candyland_now',
          name: 'Candyland Now / Novella Chocolate',
          brand: 'Ismail Industries (Pakistan)',
          imageUrl: '',
          ethicsScore: 8.5,
          description:
              'Pakistani-made chocolate bar and snack alternative replacing international boycotted candy brands.',
          tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
          comparisonMetric: 'Boycott-Free Local Chocolate',
          category: 'Chocolates',
          priceEstimate: 'PKR 60',
          carbonFootprintReduction: -25.0,
          certifications: 'Halal Certified, Made in Pakistan',
        ),
      ];
    }

    // Milk, Dairy & Tea
    if (lower.contains('milk') ||
        lower.contains('dairy') ||
        lower.contains('oat') ||
        lower.contains('tea') ||
        lower.contains('coffee')) {
      return const [
        AlternativeProductModel(
          id: 'pk_olpers',
          name: 'Olper\'s Full Cream Milk',
          brand: 'FrieslandCampina Engro Pakistan',
          imageUrl: '',
          ethicsScore: 8.9,
          description:
              'UHT processed milk sourced from Pakistani dairy farms with strict quality checks and Halal compliance.',
          tagBadges: ['Boycott-Free', 'Available in Pakistan', 'Halal'],
          comparisonMetric: 'Locally Sourced Pakistani Dairy',
          category: 'Dairy & Milk',
          priceEstimate: 'PKR 320',
          carbonFootprintReduction: -35.0,
          certifications: 'PFA Approved, Halal Certified',
        ),
        AlternativeProductModel(
          id: 'pk_nurpur',
          name: 'Nurpur Milk & Butter',
          brand: 'Fauji Foods (Pakistan)',
          imageUrl: '',
          ethicsScore: 8.8,
          description:
              '100% Pakistani dairy produced in Bhalwal with transparent local farm sourcing.',
          tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
          comparisonMetric: 'Pure Local Dairy Alternative',
          category: 'Dairy & Milk',
          priceEstimate: 'PKR 310',
          carbonFootprintReduction: -38.0,
          certifications: 'Halal Certified, Made in Pakistan',
        ),
        AlternativeProductModel(
          id: 'pk_tapal',
          name: 'Tapal Danedar Black Tea',
          brand: 'Tapal Tea (Pakistan)',
          imageUrl: '',
          ethicsScore: 9.2,
          description:
              'Pakistan\'s leading independent family-owned tea brand, completely free from boycott registries.',
          tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
          comparisonMetric: 'Independent Pakistani Tea Leader',
          category: 'Tea & Beverages',
          priceEstimate: 'PKR 650',
          carbonFootprintReduction: -42.0,
          certifications: 'ISO & Halal Certified',
        ),
      ];
    }

    // General / Chips / Noodles / Pantry
    return const [
      AlternativeProductModel(
        id: 'pk_national_foods',
        name: 'National Foods & Ketchups',
        brand: 'National Foods (Pakistan)',
        imageUrl: '',
        ethicsScore: 9.0,
        description:
            'Pakistani culinary staples, sauces, and spices certified Halal and widely stocked across Pakistan.',
        tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
        comparisonMetric: 'Trusted Pakistani Household Brand',
        category: 'Pantry & Snacks',
        priceEstimate: 'PKR 220',
        carbonFootprintReduction: -35.0,
        certifications: 'PSQCA, ISO & Halal Certified',
      ),
      AlternativeProductModel(
        id: 'pk_mitchells',
        name: 'Mitchell\'s Jams, Juices & Sauces',
        brand: 'Mitchell\'s Fruit Farms (Pakistan)',
        imageUrl: '',
        ethicsScore: 8.9,
        description:
            'Produced from locally grown Pakistani fruits in Renala Khurd since 1933.',
        tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
        comparisonMetric: 'Locally Grown Pakistani Produce',
        category: 'Food & Beverages',
        priceEstimate: 'PKR 280',
        carbonFootprintReduction: -40.0,
        certifications: 'Halal Certified, Made in Pakistan',
      ),
      AlternativeProductModel(
        id: 'pk_kolson',
        name: 'Kolson Slanty & Pasta',
        brand: 'Lotte Kolson (Pakistan)',
        imageUrl: '',
        ethicsScore: 8.6,
        description:
            'Popular Pakistani savory snacks, pasta, and biscuits available across grocery stores.',
        tagBadges: ['Boycott-Free', 'Available in Pakistan', 'Halal'],
        comparisonMetric: 'Local Snack Alternative',
        category: 'Snacks',
        priceEstimate: 'PKR 50',
        carbonFootprintReduction: -28.0,
        certifications: 'Halal Certified',
      ),
    ];
  }
}
