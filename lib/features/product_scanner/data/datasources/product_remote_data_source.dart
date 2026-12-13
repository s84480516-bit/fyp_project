import 'package:dio/dio.dart';
import '../../../../core/services/dio/dio_client.dart';
import '../../../../core/services/dio/endpoints.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<ProductModel> getProductByBarcode(String barcode);
  Future<List<ProductModel>> searchProducts(String query);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final DioClient _dioClient;

  ProductRemoteDataSourceImpl(this._dioClient);

  static const String _productFields =
      'code,_id,product_name,product_name_en,generic_name,generic_name_en,'
      'brands,brand_owner,image_url,image_front_url,image_front_small_url,'
      'quantity,categories,categories_tags,ingredients_text,ingredients_text_en,'
      'ingredients,ingredients_analysis_tags,additives_tags,ecoscore_grade,'
      'nova_group,nutriscore_grade,origins,origins_tags,countries,packaging,labels_tags';

  @override
  Future<ProductModel> getProductByBarcode(String barcode) async {
    try {
      final response = await _dioClient.request(
        method: 'GET',
        url: Endpoints.productByBarcode(barcode),
        requiredAuth: false,
        queryParams: {'fields': _productFields},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : Map<String, dynamic>.from(response.data as Map);

        if (data['status'] == 1 && data['product'] != null) {
          return ProductModel.fromJson(data);
        }

        // API responded cleanly, product not found in Open Food Facts
        final demoMatch = _findDemoProduct(barcode);
        if (demoMatch != null) return demoMatch;

        throw Exception('No product found in Open Food Facts for barcode $barcode.');
      }
    } on DioException catch (e) {
      final demoMatch = _findDemoProduct(barcode);
      if (demoMatch != null) return demoMatch;
      throw Exception(e.message ?? 'Could not reach Open Food Facts API.');
    }

    final demoMatch = _findDemoProduct(barcode);
    if (demoMatch != null) return demoMatch;
    throw Exception('Product lookup failed for barcode $barcode.');
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    // Primary: Open Food Facts CGI search endpoint (supports full-text search_terms)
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
          'page_size': 20,
          'fields': _productFields,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : Map<String, dynamic>.from(response.data as Map);

        if (data['products'] is List) {
          return (data['products'] as List)
              .whereType<Map>()
              .map((p) => ProductModel.fromJson(Map<String, dynamic>.from(p)))
              .where((p) => p.name.isNotEmpty && !p.name.startsWith('Product ('))
              .toList();
        }
      }
    } catch (_) {
      // Try Open Food Facts v2 search as secondary endpoint
      try {
        final v2Response = await _dioClient.request(
          method: 'GET',
          url: Endpoints.searchProductsV2,
          requiredAuth: false,
          queryParams: {
            'categories_tags_en': trimmed.toLowerCase().replaceAll(' ', '-'),
            'page_size': 20,
            'fields': _productFields,
          },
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
      } catch (_) {
        // Offline fallback only when both network requests fail
        return _demoProductsList()
            .where((p) =>
                p.name.toLowerCase().contains(trimmed.toLowerCase()) ||
                p.brand.toLowerCase().contains(trimmed.toLowerCase()))
            .toList();
      }
    }

    return [];
  }

  ProductModel? _findDemoProduct(String barcode) {
    for (final p in _demoProductsList()) {
      if (p.barcode == barcode) return p;
    }
    return null;
  }

  List<ProductModel> _demoProductsList() {
    return const [
      ProductModel(
        id: '7394376616030',
        barcode: '7394376616030',
        name: 'Oatly Barista Edition Oat Milk',
        brand: 'Oatly',
        imageUrl:
            'https://images.openfoodfacts.org/images/products/739/437/661/6030/front_en.169.400.jpg',
        quantity: '1 L',
        categories: ['Beverages', 'Plant-based foods', 'Oat milks'],
        categoryTags: ['en:plant-based-foods', 'en:oat-milks'],
        ingredientsText:
            'Water, Oats 10%, Rapeseed oil, Dipotassium phosphate, Calcium carbonate, Sea salt, Potassium iodide',
        rawIngredients: [
          'Water',
          'Oats',
          'Rapeseed oil',
          'Dipotassium phosphate',
          'Calcium carbonate',
          'Sea salt',
        ],
        ingredientsAnalysisTags: ['en:vegan', 'en:palm-oil-free'],
        ecoScore: 'B',
        novaGroup: 3,
        nutriScore: 'B',
        ethicsScore: 7.8,
        origins: 'Sweden / EU Agriculture',
        packaging: 'Tetra Pak (FSC Certified)',
        labels: ['Vegan', 'FSC Recyclable', 'Non-GMO'],
        isBoycotted: false,
      ),
      ProductModel(
        id: '7613035345678',
        barcode: '7613035345678',
        name: 'Nesquik Chocolate Drink Mix',
        brand: 'Nestlé',
        brandOwner: 'Nestlé S.A.',
        imageUrl:
            'https://images.openfoodfacts.org/images/products/761/303/534/5678/front_en.4.400.jpg',
        quantity: '400 g',
        categories: ['Breakfasts', 'Cocoa and chocolate powders'],
        categoryTags: ['en:cocoa-and-chocolate-powders', 'en:chocolate-powders'],
        ingredientsText:
            'Sugar, Cocoa powder, Soy lecithin, Salt, Artificial flavour (Vanillin), Cinnamon, Palm oil derivatives',
        rawIngredients: [
          'Sugar',
          'Cocoa powder',
          'Soy lecithin',
          'Salt',
          'Artificial flavour',
          'Palm oil derivatives',
        ],
        ingredientsAnalysisTags: ['en:palm-oil'],
        ecoScore: 'D',
        novaGroup: 4,
        nutriScore: 'D',
        ethicsScore: 2.3,
        origins: 'Uncertified Cocoa & Sugar',
        packaging: 'Plastic Container #5',
        labels: ['Contains Soy'],
        isBoycotted: true,
      ),
      ProductModel(
        id: '5449000000996',
        barcode: '5449000000996',
        name: 'Coca-Cola Original Taste',
        brand: 'The Coca-Cola Company',
        brandOwner: 'The Coca-Cola Company',
        imageUrl:
            'https://images.openfoodfacts.org/images/products/544/900/000/0996/front_en.385.400.jpg',
        quantity: '330 ml',
        categories: ['Beverages', 'Carbonated drinks', 'Sodas'],
        categoryTags: ['en:carbonated-drinks', 'en:colas'],
        ingredientsText:
            'Carbonated Water, Sugar, Caramel Color E150d, Phosphoric Acid, Natural Flavourings, Caffeine',
        rawIngredients: [
          'Carbonated Water',
          'Sugar',
          'Caramel Color E150d',
          'Phosphoric Acid',
          'Natural Flavourings',
          'Caffeine',
        ],
        ingredientsAnalysisTags: ['en:vegan', 'en:palm-oil-free'],
        additivesTags: ['en:e150d', 'en:e338'],
        ecoScore: 'E',
        novaGroup: 4,
        nutriScore: 'E',
        ethicsScore: 2.1,
        origins: 'Multi-Region High Water Footprint',
        packaging: 'Aluminum Can (Single Use)',
        labels: ['High Sugar'],
        isBoycotted: true,
      ),
      ProductModel(
        id: '5010029000100',
        barcode: '5010029000100',
        name: 'Clipper Organic Fairtrade Everyday Tea',
        brand: 'Clipper Teas',
        imageUrl:
            'https://images.openfoodfacts.org/images/products/501/002/900/0100/front_en.100.400.jpg',
        quantity: '80 bags / 250 g',
        categories: ['Beverages', 'Teas', 'Fairtrade Certified'],
        categoryTags: ['en:teas', 'en:black-teas'],
        ingredientsText: 'Organically grown black tea 100%',
        rawIngredients: ['Organic Black Tea'],
        ingredientsAnalysisTags: ['en:vegan', 'en:palm-oil-free'],
        ecoScore: 'A',
        novaGroup: 1,
        nutriScore: 'A',
        ethicsScore: 9.6,
        origins: 'Fairtrade Co-operatives (India & East Africa)',
        packaging: '100% Biodegradable & Plastic-Free Bags',
        labels: ['Organic', 'Fairtrade', 'Plastic-Free', 'B-Corp Certified'],
        isBoycotted: false,
      ),
    ];
  }
}
