import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.barcode,
    required super.name,
    required super.brand,
    super.brandOwner,
    required super.imageUrl,
    super.quantity,
    super.categories,
    super.categoryTags,
    super.ingredientsText,
    super.rawIngredients,
    super.ingredientsAnalysisTags,
    super.additivesTags,
    super.ecoScore,
    super.novaGroup,
    super.nutriScore,
    super.ethicsScore,
    super.origins,
    super.packaging,
    super.labels,
    super.isBoycotted,
  });

  static String _firstNonEmpty(List<dynamic> candidates, String fallback) {
    for (final c in candidates) {
      final str = c?.toString().trim() ?? '';
      if (str.isNotEmpty && str != 'null') return str;
    }
    return fallback;
  }

  static bool _matchesBoycottKeywords(String combinedBrandText) {
    final lower = combinedBrandText
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ë', 'e')
        .replaceAll(RegExp(r"['’`]"), '')
        .replaceAll(RegExp(r'[\-_.]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (lower.isEmpty) return false;

    const keywords = [
      'nestle',
      'nesquik',
      'kitkat',
      'nespresso',
      'maggi',
      'purina',
      'gerber',
      'cerelac',
      'milo',
      'nido',
      'lactogen',
      'bunyad',
      'fruita vitals',
      'coca cola',
      'coke',
      'fanta',
      'sprite',
      'minute maid',
      'dasani',
      'powerade',
      'costa coffee',
      'pepsi',
      'pepsico',
      'frito lay',
      'lays',
      'kurkure',
      'wavy',
      'doritos',
      'cheetos',
      'quaker',
      'sodastream',
      'sabra',
      'gatorade',
      'mirinda',
      'mountain dew',
      'sting',
      'aquafina',
      'slice',
      'tropicana',
      '7up',
      'mcdonald',
      'mcdonalds',
      'starbucks',
      'puma',
      'carrefour',
      'danone',
      'activia',
      'alpro',
      'evian',
      'volvic',
      'unilever',
      'dove',
      'knorr',
      'lipton',
      'magnum',
      'hellmann',
      'vaseline',
      'rexona',
      'mondelez',
      'cadbury',
      'oreo',
      'milka',
      'toblerone',
      'belvita',
      'trident',
      'kraft',
      'heinz',
      'kellogg',
      'kelloggs',
      'mars',
    ];

    return keywords.any(
      (k) => RegExp('\\b${RegExp.escape(k)}\\b').hasMatch(lower),
    );
  }

  static double _computeEthicsScore({
    required String ecoScore,
    required String nutriScore,
    required int? novaGroup,
    required List<String> labels,
    required List<String> analysisTags,
    required bool isBoycotted,
  }) {
    double score = 6.2;

    switch (ecoScore) {
      case 'A':
        score += 1.5;
        break;
      case 'B':
        score += 0.9;
        break;
      case 'C':
        score += 0.1;
        break;
      case 'D':
        score -= 0.7;
        break;
      case 'E':
        score -= 1.4;
        break;
    }

    switch (nutriScore) {
      case 'A':
        score += 0.9;
        break;
      case 'B':
        score += 0.5;
        break;
      case 'D':
        score -= 0.5;
        break;
      case 'E':
        score -= 1.0;
        break;
    }

    if (novaGroup != null) {
      if (novaGroup == 1) score += 0.8;
      if (novaGroup == 2) score += 0.3;
      if (novaGroup == 3) score -= 0.2;
      if (novaGroup == 4) score -= 0.8;
    }

    final lowerLabels = labels.join(' ').toLowerCase();
    if (lowerLabels.contains('organic') || lowerLabels.contains('bio')) score += 0.5;
    if (lowerLabels.contains('fair') || lowerLabels.contains('fairtrade')) score += 0.6;
    if (lowerLabels.contains('vegan')) score += 0.2;

    if (analysisTags.any((t) => t.contains('palm-oil-free'))) {
      score += 0.4;
    } else if (analysisTags.any((t) => t == 'en:palm-oil')) {
      score -= 0.7;
    }

    if (isBoycotted) {
      score -= 3.5;
      if (score > 4.2) score = 4.2;
    }

    final clamped = score.clamp(1.0, 9.8);
    return double.parse(clamped.toStringAsFixed(1));
  }

  static String _formatEnglishTag(String tag) {
    var cleaned = tag.trim();
    final colonIdx = cleaned.indexOf(':');
    if (colonIdx > 0 && colonIdx <= 4) {
      cleaned = cleaned.substring(colonIdx + 1);
    }
    cleaned = cleaned.replaceAll('-', ' ').replaceAll('_', ' ').trim();
    if (cleaned.isEmpty) return '';
    return cleaned
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static bool _isLikelyNonEnglish(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    if (RegExp(r'[\u0600-\u06FF\u0400-\u04FF\u4E00-\u9FFF\u3040-\u30FF]').hasMatch(trimmed)) {
      return true;
    }
    if (RegExp(r'[àâçéèêëîïôùûüÿñßäö]').hasMatch(trimmed.toLowerCase())) {
      return true;
    }
    final lower = ' ${trimmed.toLowerCase()} ';
    const foreignWords = [
      ' eau ', ' sucre ', ' sel ', ' lait ', ' farine ', ' huile ', ' beurre ',
      ' pate ', ' poudre ', ' arome ', ' ble ', ' soja ', ' oeuf ', ' oeufs ',
      ' wasser ', ' zucker ', ' salz ', ' milch ', ' mehl ', ' ol ',
      ' agua ', ' azucar ', ' leche ', ' harina ', ' aceite ',
    ];
    return foreignWords.any((w) => lower.contains(w));
  }

  static String _englishizeIngredient(String raw) {
    var cleaned = raw.trim();
    if (cleaned.isEmpty) return '';

    if (RegExp(r'^[a-z]{2}:').hasMatch(cleaned)) {
      cleaned = _formatEnglishTag(cleaned);
    }

    final lower = cleaned
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('ü', 'u')
        .replaceAll('ö', 'o')
        .replaceAll('ä', 'a')
        .replaceAll('ñ', 'n');

    const dictionary = {
      'eau': 'Water',
      'wasser': 'Water',
      'agua': 'Water',
      'sucre': 'Sugar',
      'zucker': 'Sugar',
      'azucar': 'Sugar',
      'sel': 'Salt',
      'salz': 'Salt',
      'sal': 'Salt',
      'lait': 'Milk',
      'milch': 'Milk',
      'leche': 'Milk',
      'lait ecreme': 'Skimmed Milk',
      'lait entier': 'Whole Milk',
      'farine de ble': 'Wheat Flour',
      'farine': 'Flour',
      'weizenmehl': 'Wheat Flour',
      'harina de trigo': 'Wheat Flour',
      'huile de palme': 'Palm Oil',
      'palmol': 'Palm Oil',
      'aceite de palma': 'Palm Oil',
      'huile de tournesol': 'Sunflower Oil',
      'aceite de girasol': 'Sunflower Oil',
      'sonnenblumenol': 'Sunflower Oil',
      'huile de colza': 'Rapeseed Oil',
      'huile vegetale': 'Vegetable Oil',
      'graisse vegetale': 'Vegetable Fat',
      'beurre de cacao': 'Cocoa Butter',
      'kakaobutter': 'Cocoa Butter',
      'pate de cacao': 'Cocoa Mass',
      'kakaomasse': 'Cocoa Mass',
      'poudre de cacao': 'Cocoa Powder',
      'cacao maigre': 'Reduced-Fat Cocoa',
      'cacao': 'Cocoa',
      'lecithine de soja': 'Soy Lecithin',
      'lecithines': 'Lecithins',
      'emulsifiant': 'Emulsifier',
      'arome': 'Flavouring',
      'aromes': 'Flavourings',
      'arome naturel': 'Natural Flavouring',
      'vanilline': 'Vanillin',
      'sirop de glucose': 'Glucose Syrup',
      'sirop de fructose': 'Fructose Syrup',
      'amidon': 'Starch',
      'amidon de mais': 'Corn Starch',
      'oeufs': 'Eggs',
      'oeuf': 'Egg',
      'beurre': 'Butter',
      'noisettes': 'Hazelnuts',
      'amandes': 'Almonds',
      'avoine': 'Oats',
      'flocons d avoine': 'Oat Flakes',
      'acidifiant': 'Acidulant',
      'acide citrique': 'Citric Acid',
      'correcteur d acidite': 'Acidity Regulator',
      'conservateur': 'Preservative',
      'colorant': 'Colorant',
      'poudre a lever': 'Raising Agent',
    };

    for (final entry in dictionary.entries) {
      if (lower == entry.key) {
        return entry.value;
      }
    }

    // If still contains non-Latin script, return clean generic label rather than unreadable text
    if (RegExp(r'[\u0600-\u06FF\u0400-\u04FF\u4E00-\u9FFF\u3040-\u30FF]').hasMatch(cleaned)) {
      return '';
    }

    return cleaned;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final data = json.containsKey('product') && json['product'] is Map
        ? Map<String, dynamic>.from(json['product'] as Map)
        : json;

    final id = _firstNonEmpty([data['_id'], data['id'], data['code']], 'unknown');
    final barcode = _firstNonEmpty([data['code'], data['barcode']], id);
    final name = _firstNonEmpty(
      [
        data['product_name_en'],
        data['generic_name_en'],
        data['product_name'],
        data['abbreviated_product_name'],
        data['generic_name'],
        data['name'],
      ],
      'Product ($barcode)',
    );
    final brand = _firstNonEmpty(
      [data['brands'], data['brand'], data['brand_owner']],
      'Independent Producer',
    );
    final brandOwner = _firstNonEmpty([data['brand_owner']], '');
    final imageUrl = _firstNonEmpty(
      [
        data['image_front_url'],
        data['image_url'],
        data['image_front_small_url'],
        data['imageUrl'],
      ],
      '',
    );
    final quantity = _firstNonEmpty([data['quantity']], '');

    List<String> categoriesList = [];
    if (data['categories_tags'] is List && (data['categories_tags'] as List).isNotEmpty) {
      categoriesList = (data['categories_tags'] as List)
          .where((e) => e.toString().startsWith('en:'))
          .map((e) => _formatEnglishTag(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (categoriesList.isEmpty &&
        data['categories'] is String &&
        (data['categories'] as String).trim().isNotEmpty) {
      categoriesList = (data['categories'] as String)
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final categoryTags = (data['categories_tags'] is List)
        ? (data['categories_tags'] as List).map((e) => e.toString()).toList()
        : (data['categoryTags'] is List)
            ? (data['categoryTags'] as List).map((e) => e.toString()).toList()
            : <String>[];

    final ingredientsText = _firstNonEmpty(
      [data['ingredients_text_en'], data['ingredients_text']],
      '',
    );

    List<String> rawIngredients = [];
    if (data['ingredients'] is List && (data['ingredients'] as List).isNotEmpty) {
      for (final i in data['ingredients'] as List) {
        if (i is Map) {
          final ingId = i['id']?.toString().trim() ?? '';
          final ingText = i['text']?.toString().trim() ?? '';

          // Prefer canonical English Open Food Facts ID when text is non-English
          String resolved = '';
          if (ingId.startsWith('en:')) {
            if (ingText.isNotEmpty && !_isLikelyNonEnglish(ingText)) {
              resolved = ingText;
            } else {
              resolved = _formatEnglishTag(ingId);
            }
          } else {
            resolved = _englishizeIngredient(ingText.isNotEmpty ? ingText : ingId);
          }

          if (resolved.isNotEmpty) {
            rawIngredients.add(resolved);
          }
        } else {
          final resolved = _englishizeIngredient(i.toString());
          if (resolved.isNotEmpty) rawIngredients.add(resolved);
        }
      }
    } else if (data['rawIngredients'] is List && (data['rawIngredients'] as List).isNotEmpty) {
      rawIngredients = (data['rawIngredients'] as List)
          .map((e) => _englishizeIngredient(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (ingredientsText.isNotEmpty) {
      rawIngredients = ingredientsText
          .split(RegExp(r'[,;]'))
          .map((e) => _englishizeIngredient(e))
          .where((e) => e.isNotEmpty)
          .toList();
    }

    // Fallback to Open Food Facts English ingredient tags if structured list/text was empty or non-English
    if (rawIngredients.isEmpty && data['ingredients_tags'] is List) {
      rawIngredients = (data['ingredients_tags'] as List)
          .where((e) => e.toString().startsWith('en:') || !e.toString().contains(':'))
          .map((e) => _formatEnglishTag(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
    }

    if (rawIngredients.isEmpty && data['ingredients_hierarchy'] is List) {
      rawIngredients = (data['ingredients_hierarchy'] as List)
          .where((e) => e.toString().startsWith('en:'))
          .map((e) => _formatEnglishTag(e.toString()))
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();
    }

    // Deduplicate while preserving order
    final seenIng = <String>{};
    rawIngredients = rawIngredients.where((item) {
      final key = item.toLowerCase();
      if (seenIng.contains(key)) return false;
      seenIng.add(key);
      return true;
    }).toList();

    final resolvedIngredientsText = rawIngredients.isNotEmpty
        ? rawIngredients.join(', ')
        : (_isLikelyNonEnglish(ingredientsText) ? '' : ingredientsText);

    final analysisTags = (data['ingredients_analysis_tags'] is List)
        ? (data['ingredients_analysis_tags'] as List).map((e) => e.toString()).toList()
        : (data['ingredientsAnalysisTags'] is List)
            ? (data['ingredientsAnalysisTags'] as List).map((e) => e.toString()).toList()
            : <String>[];

    final additivesTags = (data['additives_tags'] is List)
        ? (data['additives_tags'] as List).map((e) => e.toString()).toList()
        : (data['additivesTags'] is List)
            ? (data['additivesTags'] as List).map((e) => e.toString()).toList()
            : <String>[];

    String rawEco = _firstNonEmpty([data['ecoscore_grade'], data['ecoScore']], 'N/A').toUpperCase();
    if (rawEco == 'UNKNOWN' || rawEco == 'NOT-APPLICABLE') rawEco = 'N/A';

    final novaGroup = int.tryParse(data['nova_group']?.toString() ?? '');

    String rawNutri = _firstNonEmpty([data['nutriscore_grade'], data['nutriScore']], 'N/A').toUpperCase();
    if (rawNutri == 'UNKNOWN' || rawNutri == 'NOT-APPLICABLE') rawNutri = 'N/A';

    final origins = _firstNonEmpty(
      [
        if (data['origins_tags'] is List && (data['origins_tags'] as List).isNotEmpty)
          _formatEnglishTag((data['origins_tags'] as List).first.toString()),
        data['origins'],
        data['countries'],
      ],
      'Origin unspecified',
    );
    final packaging = _firstNonEmpty([data['packaging']], 'Standard Packaging');

    List<String> labelsList = [];
    if (data['labels_tags'] is List) {
      labelsList = (data['labels_tags'] as List)
          .where((l) => l.toString().startsWith('en:') || !l.toString().contains(':'))
          .map((l) => _formatEnglishTag(l.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (data['labels'] is List) {
      labelsList = (data['labels'] as List).map((e) => e.toString()).toList();
    }

    final isBoycotted = data['isBoycotted'] == true ||
        _matchesBoycottKeywords('$brand $brandOwner $name');

    final parsedExplicitScore = double.tryParse(data['ethicsScore']?.toString() ?? '');
    final ethicsScore = parsedExplicitScore ??
        _computeEthicsScore(
          ecoScore: rawEco,
          nutriScore: rawNutri,
          novaGroup: novaGroup,
          labels: labelsList,
          analysisTags: analysisTags,
          isBoycotted: isBoycotted,
        );

    return ProductModel(
      id: id,
      barcode: barcode,
      name: name,
      brand: brand,
      brandOwner: brandOwner,
      imageUrl: imageUrl,
      quantity: quantity,
      categories: categoriesList,
      categoryTags: categoryTags,
      ingredientsText: resolvedIngredientsText,
      rawIngredients: rawIngredients,
      ingredientsAnalysisTags: analysisTags,
      additivesTags: additivesTags,
      ecoScore: rawEco,
      novaGroup: novaGroup,
      nutriScore: rawNutri,
      ethicsScore: ethicsScore,
      origins: origins,
      packaging: packaging,
      labels: labelsList,
      isBoycotted: isBoycotted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'barcode': barcode,
      'product_name': name,
      'brands': brand,
      'brand_owner': brandOwner,
      'image_url': imageUrl,
      'quantity': quantity,
      'categories': categories.join(', '),
      'categoryTags': categoryTags,
      'ingredients_text': ingredientsText,
      'rawIngredients': rawIngredients,
      'ingredientsAnalysisTags': ingredientsAnalysisTags,
      'additivesTags': additivesTags,
      'ecoscore_grade': ecoScore,
      'nova_group': novaGroup,
      'nutriscore_grade': nutriScore,
      'ethicsScore': ethicsScore,
      'origins': origins,
      'packaging': packaging,
      'labels': labels,
      'isBoycotted': isBoycotted,
    };
  }

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      barcode: product.barcode,
      name: product.name,
      brand: product.brand,
      brandOwner: product.brandOwner,
      imageUrl: product.imageUrl,
      quantity: product.quantity,
      categories: product.categories,
      categoryTags: product.categoryTags,
      ingredientsText: product.ingredientsText,
      rawIngredients: product.rawIngredients,
      ingredientsAnalysisTags: product.ingredientsAnalysisTags,
      additivesTags: product.additivesTags,
      ecoScore: product.ecoScore,
      novaGroup: product.novaGroup,
      nutriScore: product.nutriScore,
      ethicsScore: product.ethicsScore,
      origins: product.origins,
      packaging: product.packaging,
      labels: product.labels,
      isBoycotted: product.isBoycotted,
    );
  }
}
