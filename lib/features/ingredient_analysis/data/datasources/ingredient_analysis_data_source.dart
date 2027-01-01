import '../../../../core/services/firebase/firebase_service.dart';
import '../../domain/entities/ingredient_item.dart';
import 'package:cleanarchitecturetemplate/features/product_scanner/domain/entities/product.dart';
import '../models/ingredient_item_model.dart';

abstract class IngredientAnalysisDataSource {
  Future<List<IngredientItemModel>> analyzeIngredients(Product product);
}

class IngredientAnalysisDataSourceImpl implements IngredientAnalysisDataSource {
  final FirebaseService _firebaseService;

  IngredientAnalysisDataSourceImpl(this._firebaseService);

  @override
  Future<List<IngredientItemModel>> analyzeIngredients(Product product) async {
    final rawList = product.rawIngredients.isNotEmpty
        ? product.rawIngredients
        : product.ingredientsText
            .split(RegExp(r'[,;]'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

    final isProductVegan = product.ingredientsAnalysisTags.any((t) => t == 'en:vegan') ||
        product.labels.any((l) => l.toLowerCase().contains('vegan'));
    final isProductOrganic = product.labels.any(
      (l) => l.toLowerCase().contains('organic') || l.toLowerCase().contains('bio'),
    );
    final isProductPalmOilFree = product.ingredientsAnalysisTags.any((t) => t == 'en:palm-oil-free');

    final results = <IngredientItemModel>[];

    for (final rawName in rawList) {
      final clean = _cleanIngredientName(rawName);
      if (clean.isEmpty) continue;

      // Check Firebase Firestore custom rules first if initialized
      final firestoreRule = await _firebaseService.getIngredientRule(clean);
      if (firestoreRule != null) {
        results.add(IngredientItemModel.fromJson({
          'name': clean,
          ...firestoreRule,
        }));
        continue;
      }

      results.add(_analyzeIngredient(
        clean,
        defaultVegan: isProductVegan,
        defaultOrganic: isProductOrganic,
        defaultPalmOilFree: isProductPalmOilFree,
      ));
    }

    // Also include explicit additives reported by Open Food Facts if not already covered
    for (final tag in product.additivesTags) {
      final code = tag.replaceAll('en:', '').toUpperCase();
      final alreadyListed = results.any(
        (item) => item.name.toUpperCase().contains(code),
      );
      if (!alreadyListed && code.isNotEmpty) {
        results.add(_analyzeAdditiveCode(code, defaultVegan: isProductVegan));
      }
    }

    if (results.isEmpty) {
      return _estimateCategoryIngredients(
        product,
        defaultVegan: isProductVegan,
        defaultOrganic: isProductOrganic,
        defaultPalmOilFree: isProductPalmOilFree,
      );
    }

    return results;
  }

  List<IngredientItemModel> _estimateCategoryIngredients(
    Product product, {
    required bool defaultVegan,
    required bool defaultOrganic,
    required bool defaultPalmOilFree,
  }) {
    final text = '${product.name} ${product.brand} ${product.categories.join(' ')}'.toLowerCase();

    List<String> estimatedNames;
    if (text.contains('lay') || text.contains('chip') || text.contains('crisp') || text.contains('slanty')) {
      estimatedNames = ['Potatoes', 'Vegetable Oil (Palm Olein)', 'Salt', 'Seasoning & Flavourings'];
    } else if (text.contains('nimko') || text.contains('namkeen') || text.contains('dal') || text.contains('sev')) {
      estimatedNames = ['Gram Flour (Besan)', 'Lentils', 'Peanuts', 'Vegetable Oil', 'Salt & Spices'];
    } else if (text.contains('biscuit') || text.contains('cookie') || text.contains('donut') || text.contains('cake') || text.contains('wafer')) {
      estimatedNames = ['Wheat Flour', 'Sugar', 'Vegetable Fat (Palm Oil)', 'Milk Solids', 'Raising Agents'];
    } else if (text.contains('cola') || text.contains('soda') || text.contains('pepsi') || text.contains('sprite') || text.contains('fanta')) {
      estimatedNames = ['Carbonated Water', 'Sugar', 'Caramel Color E150d', 'Phosphoric Acid', 'Natural Flavourings', 'Caffeine'];
    } else if (text.contains('chocolate') || text.contains('cocoa') || text.contains('nesquik')) {
      estimatedNames = ['Sugar', 'Cocoa Powder', 'Vegetable Fat', 'Soy Lecithin', 'Vanillin Flavouring'];
    } else if (text.contains('noodle') || text.contains('pasta') || text.contains('maggi') || text.contains('shoop')) {
      estimatedNames = ['Wheat Flour', 'Palm Oil', 'Salt', 'Monosodium Glutamate (Seasoning)', 'Spices'];
    } else if (text.contains('tea') || text.contains('chai')) {
      estimatedNames = ['Black Tea Leaves'];
    } else if (text.contains('milk') || text.contains('dairy')) {
      estimatedNames = ['Standardized Cow Milk'];
    } else {
      return [
        IngredientItemModel(
          name: 'Ingredients Not Listed Yet',
          status: (product.novaGroup ?? 2) >= 4
              ? IngredientSafetyStatus.attention
              : IngredientSafetyStatus.safe,
          explanation:
              'Exact ingredient text has not been submitted to Open Food Facts for "${product.name}". Eco-Score, Nutri-Score, and boycott verification are shown above.',
          riskCategory: 'Incomplete Label Data',
          safetyBadgeText: (product.novaGroup ?? 2) >= 4 ? 'Attention' : 'Info',
          isOrganic: defaultOrganic,
          isVegan: defaultVegan,
          isPalmOilFree: defaultPalmOilFree,
        ),
      ];
    }

    return estimatedNames.map((name) {
      final analyzed = _analyzeIngredient(
        name,
        defaultVegan: defaultVegan,
        defaultOrganic: defaultOrganic,
        defaultPalmOilFree: defaultPalmOilFree,
      );
      return IngredientItemModel(
        name: analyzed.name,
        status: analyzed.status,
        explanation: '${analyzed.explanation} (Estimated from typical ${product.categories.isNotEmpty ? product.categories.first : 'category'} formulation; exact label not yet on Open Food Facts.)',
        riskCategory: 'Estimated • ${analyzed.riskCategory}',
        safetyBadgeText: analyzed.safetyBadgeText,
        isOrganic: analyzed.isOrganic,
        isVegan: analyzed.isVegan,
        isPalmOilFree: analyzed.isPalmOilFree,
      );
    }).toList();
  }

  String _cleanIngredientName(String raw) {
    return raw
        .replaceAll(RegExp(r'^\d+([.,]\d+)?%\s*'), '')
        .replaceAll(RegExp(r'\s*\(\d+([.,]\d+)?%\)'), '')
        .replaceAll(RegExp(r'[()\[\]*_]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  IngredientItemModel _analyzeAdditiveCode(String code, {required bool defaultVegan}) {
    final lower = code.toLowerCase();
    if (lower.contains('e150') ||
        lower.contains('e102') ||
        lower.contains('e110') ||
        lower.contains('e129') ||
        lower.contains('e211') ||
        lower.contains('e250') ||
        lower.contains('e951')) {
      return IngredientItemModel(
        name: 'Additive $code',
        status: IngredientSafetyStatus.harmful,
        explanation:
            'Flagged synthetic food additive ($code) detected in Open Food Facts metadata. Linked to hyperactivity, metabolic, or preservative sensitivity concerns.',
        riskCategory: 'Flagged Additive',
        safetyBadgeText: 'Harmful',
        isOrganic: false,
        isVegan: defaultVegan,
        isPalmOilFree: true,
      );
    }

    if (lower.contains('e338') ||
        lower.contains('e340') ||
        lower.contains('e471') ||
        lower.contains('e950') ||
        lower.contains('e955')) {
      return IngredientItemModel(
        name: 'Additive $code',
        status: IngredientSafetyStatus.attention,
        explanation:
            'Industrial food additive ($code) identified via Open Food Facts. Best consumed in moderation.',
        riskCategory: 'Processed Additive',
        safetyBadgeText: 'Requires Attention',
        isOrganic: false,
        isVegan: !lower.contains('e471') && defaultVegan,
        isPalmOilFree: !lower.contains('e471'),
      );
    }

    return IngredientItemModel(
      name: 'Additive $code',
      status: IngredientSafetyStatus.safe,
      explanation:
          'Common food additive ($code) reported by Open Food Facts with low toxicological risk.',
      riskCategory: 'Food Additive',
      safetyBadgeText: 'Safe',
      isOrganic: false,
      isVegan: defaultVegan,
      isPalmOilFree: true,
    );
  }

  IngredientItemModel _analyzeIngredient(
    String name, {
    required bool defaultVegan,
    required bool defaultOrganic,
    required bool defaultPalmOilFree,
  }) {
    final lower = name.toLowerCase();

    if (lower.contains('palm') || lower.contains('palmate')) {
      return IngredientItemModel(
        name: name,
        status: IngredientSafetyStatus.harmful,
        explanation:
            'Associated with tropical deforestation, peatland destruction, and high saturated palmitic acid.',
        riskCategory: 'Ecological & Health Hazard',
        safetyBadgeText: 'Harmful',
        isOrganic: false,
        isVegan: true,
        isPalmOilFree: false,
      );
    }

    if (lower.contains('caramel') ||
        lower.contains('e150') ||
        lower.contains('aspartame') ||
        lower.contains('acesulfame') ||
        lower.contains('nitrite') ||
        lower.contains('benzoate') ||
        lower.contains('red 40') ||
        lower.contains('yellow 5') ||
        lower.contains('e102') ||
        lower.contains('e129')) {
      return IngredientItemModel(
        name: name,
        status: IngredientSafetyStatus.harmful,
        explanation:
            'Synthetic food colorant, artificial sweetener, or chemical preservative flagged for long-term health risk.',
        riskCategory: 'Synthetic Additive',
        safetyBadgeText: 'Harmful',
        isOrganic: false,
        isVegan: true,
        isPalmOilFree: true,
      );
    }

    if (lower.contains('gelatin') || lower.contains('carmine') || lower.contains('e120')) {
      return IngredientItemModel(
        name: name,
        status: IngredientSafetyStatus.attention,
        explanation:
            'Animal-derived ingredient. Not suitable for vegan, vegetarian, or certain religious dietary guidelines unless certified.',
        riskCategory: 'Animal Derivative',
        safetyBadgeText: 'Requires Attention',
        isOrganic: false,
        isVegan: false,
        isPalmOilFree: true,
      );
    }

    if (lower.contains('alcohol') || lower.contains('ethanol') || lower.contains('wine') || lower.contains('rum')) {
      return IngredientItemModel(
        name: name,
        status: IngredientSafetyStatus.attention,
        explanation:
            'Contains alcohol or fermented spirit residue. Requires dietary attention for alcohol-free preferences.',
        riskCategory: 'Alcohol / Spirit',
        safetyBadgeText: 'Requires Attention',
        isOrganic: defaultOrganic,
        isVegan: true,
        isPalmOilFree: true,
      );
    }

    if (lower.contains('sugar') ||
        lower.contains('glucose') ||
        lower.contains('fructose') ||
        lower.contains('syrup') ||
        lower.contains('dextrose') ||
        lower.contains('maltodextrin')) {
      return IngredientItemModel(
        name: name,
        status: IngredientSafetyStatus.attention,
        explanation:
            'Refined simple carbohydrate. High intake is linked to metabolic strain and glycemic spikes.',
        riskCategory: 'Refined Sweetener',
        safetyBadgeText: 'Requires Attention',
        isOrganic: defaultOrganic,
        isVegan: true,
        isPalmOilFree: true,
      );
    }

    if (lower.contains('phosphate') ||
        lower.contains('phosphoric') ||
        lower.contains('e338') ||
        lower.contains('e340') ||
        lower.contains('mono- and diglycerides') ||
        lower.contains('e471')) {
      return IngredientItemModel(
        name: name,
        status: IngredientSafetyStatus.attention,
        explanation:
            'Industrial food stabilizer or acidulant. Excessive intake may impact mineral balance.',
        riskCategory: 'Synthetic Additive',
        safetyBadgeText: 'Requires Attention',
        isOrganic: false,
        isVegan: !lower.contains('e471'),
        isPalmOilFree: !lower.contains('e471'),
      );
    }

    if (lower.contains('rapeseed') || lower.contains('canola') || lower.contains('sunflower oil')) {
      return IngredientItemModel(
        name: name,
        status: IngredientSafetyStatus.attention,
        explanation:
            'Refined plant oil commonly used for texture; generally safe in moderate amounts.',
        riskCategory: 'Refined Vegetable Oil',
        safetyBadgeText: 'Requires Attention',
        isOrganic: defaultOrganic,
        isVegan: true,
        isPalmOilFree: true,
      );
    }

    if (lower.contains('flavour') || lower.contains('flavor') || lower.contains('aroma') || lower.contains('vanillin')) {
      return IngredientItemModel(
        name: name,
        status: IngredientSafetyStatus.attention,
        explanation:
            'Added flavoring compound; exact botanical or synthetic source is often undisclosed.',
        riskCategory: 'Flavoring',
        safetyBadgeText: 'Requires Attention',
        isOrganic: false,
        isVegan: defaultVegan,
        isPalmOilFree: true,
      );
    }

    if (lower.contains('milk') || lower.contains('whey') || lower.contains('lactose') || lower.contains('egg') || lower.contains('butter')) {
      return IngredientItemModel(
        name: name,
        status: IngredientSafetyStatus.safe,
        explanation:
            'Common dairy or egg ingredient. Safe for general consumption; note allergen & non-vegan status.',
        riskCategory: 'Animal-Derived Allergen',
        safetyBadgeText: 'Safe',
        isOrganic: defaultOrganic,
        isVegan: false,
        isPalmOilFree: true,
      );
    }

    return IngredientItemModel(
      name: name,
      status: IngredientSafetyStatus.safe,
      explanation: 'Standard food ingredient with no acute toxicity or harmful synthetic markers identified.',
      riskCategory: 'Standard Ingredient',
      safetyBadgeText: 'Safe',
      isOrganic: defaultOrganic,
      isVegan: defaultVegan || lower.contains('water') || lower.contains('salt') || lower.contains('oat') || lower.contains('cocoa') || lower.contains('tea'),
      isPalmOilFree: defaultPalmOilFree || !lower.contains('oil'),
    );
  }
}
