class Endpoints {
  // Base URLs - Open Food Facts Family APIs
  static const String baseURL = "https://world.openfoodfacts.org";
  static const String pkBaseURL = "https://pk.openfoodfacts.org";
  static const String beautyBaseURL = "https://world.openbeautyfacts.org";
  static const String productsBaseURL = "https://world.openproductsfacts.org";
  static const String upcItemDbLookup = "https://api.upcitemdb.com/prod/trial/lookup";

  // Product endpoints
  static String productByBarcode(String barcode) => "/api/v2/product/$barcode.json";
  static String pkProductByBarcode(String barcode) =>
      "$pkBaseURL/api/v2/product/$barcode.json";
  static String beautyProductByBarcode(String barcode) =>
      "$beautyBaseURL/api/v2/product/$barcode.json";
  static String generalProductByBarcode(String barcode) =>
      "$productsBaseURL/api/v2/product/$barcode.json";
  static const String searchProductsV2 = "/api/v2/search";
  static const String searchProducts = "/cgi/search.pl";

  // Live Palestine Boycott Open Dataset (TechForPalestine / BDS / WhoProfits compiled dataset)
  static const String boycottBrandsCsv =
      "https://raw.githubusercontent.com/TechForPalestine/boycott-israeli-consumer-goods-dataset/main/output/csv/brands.csv";

  // Auth endpoints
  static const String signInUrl = '/users/auth/signin';
}
