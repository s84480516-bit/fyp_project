import '../../../../core/services/dio/dio_client.dart';
import '../../../../core/services/dio/dio_exceptions.dart';
import '../../../../core/services/dio/endpoints.dart';
import '../models/product_model.dart';

class ProductNotFoundException implements Exception {
  final String barcode;
  final String message;

  ProductNotFoundException(
    this.barcode, {
    this.message = 'Product not found in online registries.',
  });

  @override
  String toString() => message;
}

abstract class ProductRemoteDataSource {
  Future<ProductModel> getProductByBarcode(String barcode);
  Future<List<ProductModel>> searchProducts(String query);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final DioClient _dioClient;

  ProductRemoteDataSourceImpl(this._dioClient);

  static const String _productFields =
      'code,_id,product_name_en,product_name,generic_name_en,generic_name,'
      'abbreviated_product_name,brands,brand_owner,image_url,image_front_url,'
      'image_front_small_url,quantity,categories,categories_tags,ingredients_text_en,'
      'ingredients_text,ingredients,ingredients_tags,ingredients_hierarchy,'
      'ingredients_analysis_tags,additives_tags,allergens_tags,'
      'ecoscore_grade,nova_group,nutriscore_grade,origins,origins_tags,countries,'
      'countries_tags,packaging,labels_tags';

  @override
  Future<ProductModel> getProductByBarcode(String barcode) async {
    bool hadNetworkFailure = false;

    // Query all open registries in parallel so any barcode resolves quickly
    final results = await Future.wait<ProductModel?>([
      _tryOpenFactsLookup(
        Endpoints.productByBarcode(barcode),
        onNetworkError: () => hadNetworkFailure = true,
      ),
      _tryOpenFactsLookup(
        Endpoints.pkProductByBarcode(barcode),
        onNetworkError: () => hadNetworkFailure = true,
      ),
      _tryOpenFactsLookup(
        Endpoints.beautyProductByBarcode(barcode),
        onNetworkError: () => hadNetworkFailure = true,
      ),
      _tryOpenFactsLookup(
        Endpoints.generalProductByBarcode(barcode),
        onNetworkError: () => hadNetworkFailure = true,
      ),
      _tryUpcItemDbLookup(barcode),
    ]);

    for (final product in results) {
      if (product != null) return product;
    }

    // Check known Pakistani local catalog fallback
    final localMatch = _findLocalPakistaniProduct(barcode);
    if (localMatch != null) return localMatch;

    if (hadNetworkFailure) {
      throw ProductNotFoundException(
        barcode,
        message: 'Could not reach product servers. Enter details below to check & save locally.',
      );
    }

    final prefixHint = barcode.startsWith('896')
        ? 'Pakistani barcode (GS1 896) is not yet listed online.'
        : 'Barcode $barcode is not listed in global registries yet.';

    throw ProductNotFoundException(
      barcode,
      message: '$prefixHint Enter name & brand below to analyze and save it.',
    );
  }

  Future<ProductModel?> _tryOpenFactsLookup(
    String url, {
    required void Function() onNetworkError,
  }) async {
    try {
      final response = await _dioClient.request(
        method: 'GET',
        url: url,
        requiredAuth: false,
        queryParams: {
          'fields': _productFields,
          'lc': 'en',
        },
        receiveTimeout: const Duration(seconds: 6),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : Map<String, dynamic>.from(response.data as Map);

        if (data['status'] == 1 && data['product'] != null) {
          return ProductModel.fromJson(data);
        }
      }
    } on DioExceptions catch (e) {
      if (e.statusCode != 404) {
        onNetworkError();
      }
    } catch (_) {
      onNetworkError();
    }
    return null;
  }

  Future<ProductModel?> _tryUpcItemDbLookup(String barcode) async {
    try {
      final response = await _dioClient.request(
        method: 'GET',
        url: Endpoints.upcItemDbLookup,
        requiredAuth: false,
        queryParams: {'upc': barcode},
        receiveTimeout: const Duration(seconds: 5),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : Map<String, dynamic>.from(response.data as Map);

        final items = data['items'];
        if (items is List && items.isNotEmpty && items.first is Map) {
          final item = Map<String, dynamic>.from(items.first as Map);
          final title = item['title']?.toString().trim() ?? '';
          if (title.isEmpty) return null;

          final brand = item['brand']?.toString().trim() ?? 'Retail Brand';
          final category = item['category']?.toString().trim() ?? 'Consumer Product';
          final description = item['description']?.toString().trim() ?? '';
          final images = item['images'] is List ? item['images'] as List : const [];
          final imageUrl = images.isNotEmpty ? images.first.toString() : '';

          return ProductModel.fromJson({
            'code': barcode,
            'product_name': title,
            'brands': brand,
            'categories': category,
            'image_url': imageUrl,
            'ingredients_text': description,
            'origins': barcode.startsWith('896') ? 'Pakistan' : 'Retail Registry',
          });
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    // Primary: Open Food Facts CGI search (English UI preference)
    try {
      final response = await _dioClient.request(
        method: 'GET',
        url: Endpoints.searchProducts,
        requiredAuth: false,
        queryParams: {
          'search_terms': trimmed,
          'search_simple': 1,
          'action': 'process',
          'json': 1,
          'lc': 'en',
          'page_size': 20,
          'fields': _productFields,
        },
        receiveTimeout: const Duration(seconds: 8),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : Map<String, dynamic>.from(response.data as Map);

        if (data['products'] is List) {
          final list = (data['products'] as List)
              .whereType<Map>()
              .map((p) => ProductModel.fromJson(Map<String, dynamic>.from(p)))
              .where((p) => p.name.isNotEmpty && !p.name.startsWith('Product ('))
              .toList();
          if (list.isNotEmpty) return list;
        }
      }
    } catch (_) {
      // Secondary: Open Food Facts v2 search
      try {
        final v2Response = await _dioClient.request(
          method: 'GET',
          url: Endpoints.searchProductsV2,
          requiredAuth: false,
          queryParams: {
            'categories_tags_en': trimmed.toLowerCase().replaceAll(' ', '-'),
            'lc': 'en',
            'page_size': 20,
            'fields': _productFields,
          },
          receiveTimeout: const Duration(seconds: 8),
        );

        if (v2Response.statusCode == 200 && v2Response.data != null) {
          final data = v2Response.data is Map<String, dynamic>
              ? v2Response.data as Map<String, dynamic>
              : Map<String, dynamic>.from(v2Response.data as Map);

          if (data['products'] is List) {
            return (data['products'] as List)
                .whereType<Map>()
                .map((p) => ProductModel.fromJson(Map<String, dynamic>.from(p)))
                .toList();
          }
        }
      } catch (_) {}
    }

    // Check Pakistani local catalog fallback when query matches local brands
    return _localPakistaniCatalog()
        .where((p) =>
            p.name.toLowerCase().contains(trimmed.toLowerCase()) ||
            p.brand.toLowerCase().contains(trimmed.toLowerCase()) ||
            p.categories.join(' ').toLowerCase().contains(trimmed.toLowerCase()))
        .toList();
  }

  ProductModel? _findLocalPakistaniProduct(String barcode) {
    for (final p in _localPakistaniCatalog()) {
      if (p.barcode == barcode) return p;
    }
    return null;
  }

  List<ProductModel> _localPakistaniCatalog() {
    return const [
      ProductModel(
        id: '8961003025014',
        barcode: '8961003025014',
        name: 'Olper\'s Full Cream Milk',
        brand: 'Olper\'s (FrieslandCampina Engro Pakistan)',
        imageUrl: '',
        quantity: '1 L',
        categories: ['Dairy', 'Milk', 'Beverages'],
        categoryTags: ['en:milks', 'en:dairy'],
        ingredientsText: 'Standardized Full Cream Cow Milk',
        rawIngredients: ['Full Cream Milk'],
        ecoScore: 'B',
        novaGroup: 1,
        nutriScore: 'A',
        ethicsScore: 8.6,
        origins: 'Pakistan',
        packaging: 'Tetra Pak',
        labels: ['Halal', 'Made in Pakistan'],
        isBoycotted: false,
      ),
      ProductModel(
        id: '8961008200102',
        barcode: '8961008200102',
        name: 'Tapal Danedar Black Tea',
        brand: 'Tapal Tea',
        imageUrl: '',
        quantity: '450 g',
        categories: ['Beverages', 'Teas', 'Black teas'],
        categoryTags: ['en:teas', 'en:black-teas'],
        ingredientsText: '100% Pure Black Tea Leaves',
        rawIngredients: ['Black Tea Leaves'],
        ecoScore: 'A',
        novaGroup: 1,
        nutriScore: 'A',
        ethicsScore: 9.1,
        origins: 'Pakistan',
        packaging: 'Recyclable Paper Box',
        labels: ['Halal', 'Made in Pakistan'],
        isBoycotted: false,
      ),
      ProductModel(
        id: '8964001430019',
        barcode: '8964001430019',
        name: 'Cola Next Classic',
        brand: 'Cola Next (Mezan Group)',
        imageUrl: '',
        quantity: '500 ml',
        categories: ['Beverages', 'Carbonated drinks', 'Sodas'],
        categoryTags: ['en:sodas', 'en:colas'],
        ingredientsText: 'Carbonated Water, Sugar, Caramel Color, Natural Flavours, Caffeine',
        rawIngredients: ['Carbonated Water', 'Sugar', 'Caramel Color', 'Natural Flavours', 'Caffeine'],
        ecoScore: 'C',
        novaGroup: 4,
        nutriScore: 'D',
        ethicsScore: 7.4,
        origins: 'Pakistan',
        packaging: 'Recyclable PET Bottle',
        labels: ['Halal', 'Made in Pakistan', 'Boycott-Free'],
        isBoycotted: false,
      ),
      ProductModel(
        id: '8961014011011',
        barcode: '8961014011011',
        name: 'Peek Freans Sooper Biscuits',
        brand: 'Peek Freans (English Biscuit Manufacturers)',
        imageUrl: '',
        quantity: '150 g',
        categories: ['Snacks', 'Biscuits'],
        categoryTags: ['en:biscuits-and-cakes', 'en:biscuits'],
        ingredientsText: 'Wheat Flour, Sugar, Vegetable Fat, Eggs, Milk Solids, Salt',
        rawIngredients: ['Wheat Flour', 'Sugar', 'Vegetable Fat', 'Eggs', 'Milk Solids', 'Salt'],
        ecoScore: 'C',
        novaGroup: 4,
        nutriScore: 'D',
        ethicsScore: 7.6,
        origins: 'Pakistan',
        packaging: 'Plastic Wrapper',
        labels: ['Halal', 'Made in Pakistan'],
        isBoycotted: false,
      ),
      ProductModel(
        id: '8961002000112',
        barcode: '8961002000112',
        name: 'Pakola Ice Cream Soda',
        brand: 'Pakola (Mehran Bottlers)',
        imageUrl: '',
        quantity: '500 ml',
        categories: ['Beverages', 'Carbonated drinks', 'Sodas'],
        categoryTags: ['en:sodas'],
        ingredientsText: 'Carbonated Water, Sugar, Citric Acid, Ice Cream Soda Flavour',
        rawIngredients: ['Carbonated Water', 'Sugar', 'Citric Acid', 'Natural Flavour'],
        ecoScore: 'C',
        novaGroup: 4,
        nutriScore: 'D',
        ethicsScore: 7.9,
        origins: 'Pakistan',
        packaging: 'Recyclable Bottle / Can',
        labels: ['Halal', 'Made in Pakistan'],
        isBoycotted: false,
      ),
      ProductModel(
        id: '8961003021016',
        barcode: '8961003021016',
        name: 'Bake Parlor Special Nimko Mix',
        brand: 'Bake Parlor (Pakistan)',
        imageUrl: '',
        quantity: '150 g',
        categories: ['Snacks', 'Nimko', 'Savoury Mix'],
        categoryTags: ['en:salty-snacks', 'en:namkeen'],
        ingredientsText: 'Gram Flour, Lentils, Peanuts, Vegetable Oil, Salt, Red Chilli, Turmeric',
        rawIngredients: ['Gram Flour', 'Lentils', 'Peanuts', 'Vegetable Oil', 'Salt', 'Spices'],
        ecoScore: 'B',
        novaGroup: 3,
        nutriScore: 'C',
        ethicsScore: 8.4,
        origins: 'Pakistan',
        packaging: 'Foil Pouch',
        labels: ['Halal', 'Made in Pakistan'],
        isBoycotted: false,
      ),
    ];
  }
}
