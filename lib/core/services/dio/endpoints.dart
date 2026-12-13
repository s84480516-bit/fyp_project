class Endpoints {
  // Base URLs - Open Food Facts API
  static const String baseURL = "https://world.openfoodfacts.org";

  // Product endpoints
  static String productByBarcode(String barcode) => "/api/v2/product/$barcode.json";
  static const String searchProductsV2 = "/api/v2/search";
  static const String searchProducts = "/cgi/search.pl";

  // Live Palestine Boycott Open Dataset (TechForPalestine / BDS / WhoProfits compiled dataset)
  static const String boycottBrandsCsv =
      "https://raw.githubusercontent.com/TechForPalestine/boycott-israeli-consumer-goods-dataset/main/output/csv/brands.csv";

  // Auth endpoints
  static const String signInUrl = '/users/auth/signin';
}
