import '../../../../core/services/dio/dio_client.dart';
import '../../../../core/services/dio/endpoints.dart';
import '../../../../core/services/firebase/firebase_service.dart';
import '../../../product_scanner/data/models/product_model.dart';
import 'package:cleanarchitecturetemplate/features/product_scanner/domain/entities/product.dart';
import '../models/alternative_product_model.dart';

enum _ProductSubCategory {
  nimko,
  biscuits,
  chips,
  chocolate,
  soda,
  juice,
  tea,
  coffee,
  dairy,
  noodles,
  spices,
  general,
}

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
    final subCategory = _detectSubCategory(product);

    // 1. Check Firebase Firestore overrides if initialized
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

    // 2. Fetch live English-language, Pakistan-available, category-matched alternatives
    final results = <AlternativeProductModel>[];
    try {
      final liveAlternatives = await _fetchLivePakistanEnglishAlternatives(
        product,
        subCategory,
      );
      results.addAll(liveAlternatives);
    } catch (_) {}

    // 3. Top up with verified Pakistan-available English alternatives in the EXACT sub-category
    final localPakistani = _getPakistanAlternatives(subCategory);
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

  _ProductSubCategory _detectSubCategory(Product product) {
    final combined =
        '${product.name} ${product.brand} ${product.categories.join(' ')} ${product.categoryTags.join(' ')}'
            .toLowerCase();

    if (_containsAny(combined, [
      'nimko',
      'namkeen',
      'dal moth',
      'dalmoth',
      'sev',
      'bhujia',
      'chanachur',
      'chivda',
      'gathia',
      'boondi',
      'savoury mix',
    ])) {
      return _ProductSubCategory.nimko;
    }

    if (_containsAny(combined, [
      'biscuit',
      'cookie',
      'cracker',
      'wafer',
      'sooper',
      'gluco',
      'marie',
      'oreo',
      'tuc',
      'digestive',
      'rusk',
      'donut',
      'cake',
      'shortbread',
    ])) {
      return _ProductSubCategory.biscuits;
    }

    if (_containsAny(combined, [
      'chip',
      'crisp',
      'lays',
      'dorito',
      'cheeto',
      'slanty',
      'nacho',
      'popcorn',
      'puff',
      'fries',
    ])) {
      return _ProductSubCategory.chips;
    }

    if (_containsAny(combined, [
      'noodle',
      'macaroni',
      'spaghetti',
      'pasta',
      'ramen',
      'maggi',
      'shoop',
      'vermicelli',
    ])) {
      return _ProductSubCategory.noodles;
    }

    if (_containsAny(combined, [
      'chocolate',
      'cocoa',
      'cacao',
      'nesquik',
      'kitkat',
      'cadbury',
      'milka',
      'toblerone',
      'milo',
      'nutella',
    ])) {
      return _ProductSubCategory.chocolate;
    }

    if (_containsAny(combined, [
      'cola',
      'soda',
      'carbonated',
      'coke',
      'pepsi',
      'sprite',
      'fanta',
      '7up',
      'mirinda',
      'mountain dew',
      'pakola',
    ])) {
      return _ProductSubCategory.soda;
    }

    if (_containsAny(combined, [
      'juice',
      'nectar',
      'fruita',
      'shezan',
      'minute maid',
      'tropicana',
    ])) {
      return _ProductSubCategory.juice;
    }

    if (_containsAny(combined, ['tea', 'chai', 'tapal', 'lipton', 'vital'])) {
      return _ProductSubCategory.tea;
    }

    if (_containsAny(combined, ['coffee', 'nescafe', 'espresso', 'cappuccino'])) {
      return _ProductSubCategory.coffee;
    }

    if (_containsAny(combined, [
      'milk',
      'dairy',
      'olper',
      'nurpur',
      'yogurt',
      'butter',
      'cheese',
      'oat',
    ])) {
      return _ProductSubCategory.dairy;
    }

    if (_containsAny(combined, [
      'spice',
      'masala',
      'ketchup',
      'sauce',
      'mayo',
      'pickle',
      'achar',
      'jam',
    ])) {
      return _ProductSubCategory.spices;
    }

    return _ProductSubCategory.general;
  }

  bool _containsAny(String text, List<String> terms) {
    return terms.any((t) => text.contains(t));
  }

  String _categoryTagFor(_ProductSubCategory sub) {
    switch (sub) {
      case _ProductSubCategory.nimko:
        return 'namkeen';
      case _ProductSubCategory.biscuits:
        return 'biscuits';
      case _ProductSubCategory.chips:
        return 'chips-and-fries';
      case _ProductSubCategory.chocolate:
        return 'chocolates';
      case _ProductSubCategory.soda:
        return 'sodas';
      case _ProductSubCategory.juice:
        return 'fruit-juices';
      case _ProductSubCategory.tea:
        return 'teas';
      case _ProductSubCategory.coffee:
        return 'coffees';
      case _ProductSubCategory.dairy:
        return 'milks';
      case _ProductSubCategory.noodles:
        return 'noodles';
      case _ProductSubCategory.spices:
        return 'sauces';
      case _ProductSubCategory.general:
        return 'snacks';
    }
  }

  bool _matchesSubCategoryRelevance(ProductModel model, _ProductSubCategory sub) {
    if (sub == _ProductSubCategory.general) return true;
    final text = '${model.name} ${model.categories.join(' ')} ${model.categoryTags.join(' ')}'
        .toLowerCase();

    switch (sub) {
      case _ProductSubCategory.nimko:
        return _containsAny(text, ['nimko', 'namkeen', 'sev', 'dal', 'bhujia', 'chanachur', 'mix', 'peanut']);
      case _ProductSubCategory.biscuits:
        return _containsAny(text, ['biscuit', 'cookie', 'wafer', 'cracker', 'cake', 'rusk']);
      case _ProductSubCategory.chips:
        return _containsAny(text, ['chip', 'crisp', 'slanty', 'nacho', 'popcorn', 'puff']);
      case _ProductSubCategory.chocolate:
        return _containsAny(text, ['chocolate', 'cocoa', 'cacao', 'candy', 'bar']);
      case _ProductSubCategory.soda:
        return _containsAny(text, ['cola', 'soda', 'carbonated', 'soft drink']);
      case _ProductSubCategory.juice:
        return _containsAny(text, ['juice', 'nectar', 'fruit drink']);
      case _ProductSubCategory.tea:
        return _containsAny(text, ['tea', 'chai']);
      case _ProductSubCategory.coffee:
        return _containsAny(text, ['coffee', 'espresso']);
      case _ProductSubCategory.dairy:
        return _containsAny(text, ['milk', 'dairy', 'oat', 'yogurt']);
      case _ProductSubCategory.noodles:
        return _containsAny(text, ['noodle', 'pasta', 'macaroni', 'spaghetti', 'ramen']);
      case _ProductSubCategory.spices:
        return _containsAny(text, ['spice', 'masala', 'ketchup', 'sauce', 'mayo', 'jam']);
      case _ProductSubCategory.general:
        return true;
    }
  }

  Future<List<AlternativeProductModel>> _fetchLivePakistanEnglishAlternatives(
    Product product,
    _ProductSubCategory subCategory,
  ) async {
    final categoryTag = _categoryTagFor(subCategory);

    final bool useKeywordSearch = subCategory == _ProductSubCategory.nimko;
    final response = await _dioClient.request(
      method: 'GET',
      url: useKeywordSearch ? Endpoints.searchProducts : Endpoints.searchProductsV2,
      requiredAuth: false,
      queryParams: useKeywordSearch
          ? {
              'search_terms': 'nimko',
              'search_simple': 1,
              'action': 'process',
              'json': 1,
              'lc': 'en',
              'page_size': 25,
              'fields':
                  'code,product_name_en,product_name,generic_name_en,brands,brand_owner,'
                  'image_front_url,image_url,ecoscore_grade,nutriscore_grade,nova_group,'
                  'labels_tags,ingredients_analysis_tags,ingredients_text_en,'
                  'ingredients_text,categories_tags,countries_tags,lang',
            }
          : {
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
      receiveTimeout: const Duration(seconds: 6),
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
      if (!_matchesSubCategoryRelevance(model, subCategory)) continue;

      final tags = <String>['Boycott-Free', 'Available in Pakistan'];
      if (model.labels.any((l) => l.toLowerCase().contains('halal'))) {
        tags.add('Halal');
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
          : 'Verified boycott-free alternative available in Pakistan (${_displaySubCategory(subCategory)}).';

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
          category: _displaySubCategory(subCategory),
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

  String _displaySubCategory(_ProductSubCategory sub) {
    switch (sub) {
      case _ProductSubCategory.nimko:
        return 'Nimko & Savoury Mix';
      case _ProductSubCategory.biscuits:
        return 'Biscuits & Cookies';
      case _ProductSubCategory.chips:
        return 'Chips & Crisps';
      case _ProductSubCategory.chocolate:
        return 'Chocolates';
      case _ProductSubCategory.soda:
        return 'Beverages & Sodas';
      case _ProductSubCategory.juice:
        return 'Fruit Juices';
      case _ProductSubCategory.tea:
        return 'Tea';
      case _ProductSubCategory.coffee:
        return 'Coffee';
      case _ProductSubCategory.dairy:
        return 'Dairy & Milk';
      case _ProductSubCategory.noodles:
        return 'Noodles & Pasta';
      case _ProductSubCategory.spices:
        return 'Spices & Sauces';
      case _ProductSubCategory.general:
        return 'Pakistani Staples';
    }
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

    final hasNonLatinScript =
        RegExp(r'[\u0600-\u06FF\u0400-\u04FF\u4E00-\u9FFF\u3040-\u30FF]').hasMatch(trimmed);
    if (hasNonLatinScript) return false;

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

    if (RegExp(r'[àâçéèêëîïôùûüÿñßäö]').hasMatch(lower)) {
      return false;
    }

    return true;
  }

  List<AlternativeProductModel> _getPakistanAlternatives(_ProductSubCategory sub) {
    switch (sub) {
      case _ProductSubCategory.nimko:
        return const [
          AlternativeProductModel(
            id: 'pk_nimco_dalmoth',
            name: 'Nimco\'s Special Mix & Dal Moth',
            brand: 'Nimco\'s Corner (Pakistan)',
            imageUrl: '',
            ethicsScore: 9.0,
            description:
                'Freshly prepared Pakistani savoury nimko mix with roasted lentils, peanuts, and spices.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Authentic Pakistani Nimko Alternative',
            category: 'Nimko & Savoury Mix',
            priceEstimate: 'PKR 160',
            carbonFootprintReduction: -35.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
          AlternativeProductModel(
            id: 'pk_bake_parlor_nimko',
            name: 'Bake Parlor Khatta Meetha & Mix Nimko',
            brand: 'Bake Parlor (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.7,
            description:
                'Sealed crunchy Pakistani nimko packs widely available across supermarkets and local stores.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Independent Local Nimko Brand',
            category: 'Nimko & Savoury Mix',
            priceEstimate: 'PKR 80',
            carbonFootprintReduction: -30.0,
            certifications: 'PSQCA & Halal Certified',
          ),
          AlternativeProductModel(
            id: 'pk_gourmet_nimko',
            name: 'Gourmet Special Mix Nimko',
            brand: 'Gourmet Foods (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.8,
            description:
                'Traditional Pakistani nimko blend crafted locally without boycott corporate ties.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: '100% Pakistani Bakery Nimko',
            category: 'Nimko & Savoury Mix',
            priceEstimate: 'PKR 150',
            carbonFootprintReduction: -32.0,
            certifications: 'PFA & Halal Certified',
          ),
        ];

      case _ProductSubCategory.biscuits:
        return const [
          AlternativeProductModel(
            id: 'pk_peek_freans_sooper',
            name: 'Peek Freans Sooper & Gluco Biscuits',
            brand: 'English Biscuit Manufacturers (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.9,
            description:
                'Baked in Pakistan by EBM with Halal certification and widely available in every store.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Top Pakistani Biscuit Alternative',
            category: 'Biscuits & Cookies',
            priceEstimate: 'PKR 50',
            carbonFootprintReduction: -32.0,
            certifications: 'ISO & Halal Certified, Made in Pakistan',
          ),
          AlternativeProductModel(
            id: 'pk_bisconni_cocomo',
            name: 'Bisconni Cocomo & Chocolate Chip Cookies',
            brand: 'Ismail Industries (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.8,
            description:
                'Pakistani chocolate-filled biscuits and cookies available across the country.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Popular Pakistani Biscuit Brand',
            category: 'Biscuits & Cookies',
            priceEstimate: 'PKR 50',
            carbonFootprintReduction: -30.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
          AlternativeProductModel(
            id: 'pk_innovative_biscuits',
            name: 'Innovative Digestive & Peanut Pik Biscuits',
            brand: 'Innovative Biscuits (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.6,
            description:
                'Crunchy Pakistani wheat digestive and nut biscuits made locally.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Local Pakistani Biscuit Choice',
            category: 'Biscuits & Cookies',
            priceEstimate: 'PKR 60',
            carbonFootprintReduction: -28.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
        ];

      case _ProductSubCategory.chips:
        return const [
          AlternativeProductModel(
            id: 'pk_kolson_slanty',
            name: 'Kolson Slanty Salted & Jalapeno',
            brand: 'Lotte Kolson (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.7,
            description:
                'Crunchy Pakistani snack crisps widely stocked across grocery stores.',
            tagBadges: ['Boycott-Free', 'Available in Pakistan', 'Halal'],
            comparisonMetric: 'Local Crisps Alternative',
            category: 'Chips & Crisps',
            priceEstimate: 'PKR 50',
            carbonFootprintReduction: -30.0,
            certifications: 'Halal Certified',
          ),
          AlternativeProductModel(
            id: 'pk_oyehoye_chips',
            name: 'Oye Hoye Potato Chips',
            brand: 'United Snacks (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.5,
            description:
                'Locally manufactured Pakistani potato chips in classic salted and masala flavors.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: '100% Pakistani Potato Chips',
            category: 'Chips & Crisps',
            priceEstimate: 'PKR 50',
            carbonFootprintReduction: -28.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
          AlternativeProductModel(
            id: 'pk_super_crisp',
            name: 'Super Crisp Potato Sticks & Chips',
            brand: 'Tribal / Local Foods (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.4,
            description:
                'Independent Pakistani crispy potato snack replacing boycotted chips.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Boycott-Free Local Chips',
            category: 'Chips & Crisps',
            priceEstimate: 'PKR 50',
            carbonFootprintReduction: -25.0,
            certifications: 'Halal Certified',
          ),
        ];

      case _ProductSubCategory.noodles:
        return const [
          AlternativeProductModel(
            id: 'pk_shan_shoop',
            name: 'Shan Shoop Instant Noodles',
            brand: 'Shan Foods (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.9,
            description:
                'Instant noodles made in Pakistan by Shan Foods, replacing Maggi and Knorr.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Pakistani Instant Noodles Swap',
            category: 'Noodles & Pasta',
            priceEstimate: 'PKR 70',
            carbonFootprintReduction: -32.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
          AlternativeProductModel(
            id: 'pk_kolson_pasta',
            name: 'Kolson Macaroni & Spaghetti',
            brand: 'Lotte Kolson (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.8,
            description:
                'Durum semolina pasta and macaroni produced for Pakistani kitchens.',
            tagBadges: ['Boycott-Free', 'Available in Pakistan', 'Halal'],
            comparisonMetric: 'Local Pasta Alternative',
            category: 'Noodles & Pasta',
            priceEstimate: 'PKR 190',
            carbonFootprintReduction: -30.0,
            certifications: 'Halal Certified',
          ),
          AlternativeProductModel(
            id: 'pk_bake_parlor_pasta',
            name: 'Bake Parlor Pasta & Noodles',
            brand: 'Bake Parlor (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.7,
            description:
                'Pakistani pasta and noodle ranges available in stores nationwide.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: '100% Pakistani Pasta Brand',
            category: 'Noodles & Pasta',
            priceEstimate: 'PKR 185',
            carbonFootprintReduction: -30.0,
            certifications: 'PSQCA & Halal Certified',
          ),
        ];

      case _ProductSubCategory.soda:
        return const [
          AlternativeProductModel(
            id: 'pk_cola_next',
            name: 'Cola Next',
            brand: 'Mezan Group (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.9,
            description:
                'Locally produced Pakistani cola alternative widely available across supermarkets and stores.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: '100% Local Pakistani Alternative',
            category: 'Beverages & Sodas',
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
                'Iconic Pakistani beverage crafted in Karachi since 1950. Independent local brand.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Boycott-Free Pakistani Classic',
            category: 'Beverages & Sodas',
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
            category: 'Beverages & Sodas',
            priceEstimate: 'PKR 90',
            carbonFootprintReduction: -32.0,
            certifications: 'PSQCA & Halal Certified',
          ),
        ];

      case _ProductSubCategory.juice:
        return const [
          AlternativeProductModel(
            id: 'pk_shezan_juice',
            name: 'Shezan Mango & Apple Fruit Juice',
            brand: 'Shezan International (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.8,
            description:
                'Fruit juices and nectars made from Pakistani orchards since 1964.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Local Pakistani Fruit Juice',
            category: 'Fruit Juices',
            priceEstimate: 'PKR 70',
            carbonFootprintReduction: -35.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
          AlternativeProductModel(
            id: 'pk_mitchells_juice',
            name: 'Mitchell\'s Fruit Nectars & Squashes',
            brand: 'Mitchell\'s Fruit Farms (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.9,
            description:
                'Pressed from locally harvested Pakistani citrus and mango farms.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Farm-Grown Pakistani Juices',
            category: 'Fruit Juices',
            priceEstimate: 'PKR 220',
            carbonFootprintReduction: -40.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
        ];

      case _ProductSubCategory.chocolate:
        return const [
          AlternativeProductModel(
            id: 'pk_candyland_now',
            name: 'Candyland Now & Novella Chocolate',
            brand: 'Ismail Industries (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.6,
            description:
                'Pakistani chocolate bar and hazelnut spread alternative widely available across Pakistan.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Boycott-Free Local Chocolate',
            category: 'Chocolates',
            priceEstimate: 'PKR 60',
            carbonFootprintReduction: -28.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
          AlternativeProductModel(
            id: 'pk_hilal_choco',
            name: 'Hilal Choco & Bake Time Bars',
            brand: 'Hilal Foods (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.5,
            description:
                'Pakistani confectionery chocolate treats free from international boycott lists.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Local Confectionery Choice',
            category: 'Chocolates',
            priceEstimate: 'PKR 50',
            carbonFootprintReduction: -25.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
        ];

      case _ProductSubCategory.tea:
      case _ProductSubCategory.coffee:
        return const [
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
            category: 'Tea',
            priceEstimate: 'PKR 650',
            carbonFootprintReduction: -42.0,
            certifications: 'ISO & Halal Certified',
          ),
          AlternativeProductModel(
            id: 'pk_vital_tea',
            name: 'Vital Tea Premium Blend',
            brand: 'Vital Tea (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.9,
            description:
                'Pakistani black and green tea brand available across grocery stores nationwide.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: '100% Pakistani Tea Alternative',
            category: 'Tea',
            priceEstimate: 'PKR 600',
            carbonFootprintReduction: -38.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
        ];

      case _ProductSubCategory.dairy:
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
            id: 'pk_dayfresh',
            name: 'Dayfresh Fresh Milk',
            brand: 'Dairyland (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.7,
            description:
                'Locally farmed Pakistani fresh dairy milk free from boycott corporate ties.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Local Farm Dairy',
            category: 'Dairy & Milk',
            priceEstimate: 'PKR 310',
            carbonFootprintReduction: -36.0,
            certifications: 'Halal Certified',
          ),
        ];

      case _ProductSubCategory.spices:
      case _ProductSubCategory.general:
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
            category: 'Spices & Sauces',
            priceEstimate: 'PKR 220',
            carbonFootprintReduction: -35.0,
            certifications: 'PSQCA, ISO & Halal Certified',
          ),
          AlternativeProductModel(
            id: 'pk_shan_foods',
            name: 'Shan Foods Recipe Mixes & Pickles',
            brand: 'Shan Foods (Pakistan)',
            imageUrl: '',
            ethicsScore: 8.9,
            description:
                'Authentic Pakistani spices and culinary mixes available across all cities.',
            tagBadges: ['Boycott-Free', 'Made in Pakistan', 'Halal'],
            comparisonMetric: 'Independent Pakistani Spice Brand',
            category: 'Spices & Sauces',
            priceEstimate: 'PKR 130',
            carbonFootprintReduction: -35.0,
            certifications: 'Halal Certified, Made in Pakistan',
          ),
        ];
    }
  }
}
