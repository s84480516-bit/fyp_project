import 'package:cleanarchitecturetemplate/features/product_scanner/domain/entities/product.dart';
import '../datasources/ingredient_analysis_data_source.dart';
import '../../domain/entities/ingredient_item.dart';
import '../../domain/entities/ingredient_safety_report.dart';
import '../../domain/repositories/ingredient_analysis_repository.dart';

class IngredientAnalysisRepositoryImpl implements IngredientAnalysisRepository {
  final IngredientAnalysisDataSource _dataSource;

  IngredientAnalysisRepositoryImpl(this._dataSource);

  @override
  Future<IngredientSafetyReport> analyzeProductIngredients(Product product) async {
    final items = await _dataSource.analyzeIngredients(product);

    int safe = 0;
    int attention = 0;
    int harmful = 0;

    for (final item in items) {
      if (item.status == IngredientSafetyStatus.safe) {
        safe++;
      } else if (item.status == IngredientSafetyStatus.attention) {
        attention++;
      } else {
        harmful++;
      }
    }

    final isBoycotted = product.isBoycotted;
    final double boycottFree = isBoycotted ? 0.0 : 95.0;

    final lowerOrigins = product.origins.toLowerCase();
    final double localPct = (lowerOrigins.contains('local') ||
            lowerOrigins.contains('eu') ||
            lowerOrigins.contains('france') ||
            lowerOrigins.contains('germany') ||
            lowerOrigins.contains('sweden') ||
            lowerOrigins.contains('uk') ||
            lowerOrigins.contains('united kingdom'))
        ? 72.0
        : (lowerOrigins.contains('unspecified') ? 40.0 : 55.0);

    final hasOrganicLabel = product.labels.any(
      (l) => l.toLowerCase().contains('organic') || l.toLowerCase().contains('bio'),
    );
    double organicPct = hasOrganicLabel ? 92.0 : 48.0;
    if (product.ecoScore == 'A') organicPct = (organicPct + 12).clamp(0, 100);
    if (product.ecoScore == 'D' || product.ecoScore == 'E') {
      organicPct = (organicPct - 18).clamp(15, 100);
    }
    if (harmful > 0) {
      organicPct = (organicPct - (harmful * 10)).clamp(10, 100);
    }

    final summary = harmful > 0
        ? '$harmful high-risk items flagged. Review detailed explanations below.'
        : attention > 0
            ? '$safe safe ingredients, $attention requiring moderate attention.'
            : 'All $safe analyzed items are clear of harmful additives.';

    return IngredientSafetyReport(
      productId: product.id,
      totalCount: items.length,
      safeCount: safe,
      attentionCount: attention,
      harmfulCount: harmful,
      ingredients: items,
      localPercentage: localPct,
      boycottFreePercentage: boycottFree,
      organicPercentage: organicPct,
      summaryHeadline: summary,
    );
  }
}
