import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../data/datasources/product_remote_data_source.dart';
import '../../data/models/product_model.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product_by_barcode_usecase.dart';
import '../../domain/usecases/get_recent_scans_usecase.dart';
import '../../domain/usecases/search_products_usecase.dart';

enum ScannerStatus { initial, scanning, loading, success, error }

class ScannerProvider extends ChangeNotifier {
  final GetProductByBarcodeUseCase _getProductByBarcodeUseCase;
  final SearchProductsUseCase _searchProductsUseCase;
  final GetRecentScansUseCase _getRecentScansUseCase;
  final SaveScanUseCase? _saveScanUseCase;

  ScannerProvider({
    required GetProductByBarcodeUseCase getProductByBarcodeUseCase,
    required SearchProductsUseCase searchProductsUseCase,
    required GetRecentScansUseCase getRecentScansUseCase,
    SaveScanUseCase? saveScanUseCase,
  })  : _getProductByBarcodeUseCase = getProductByBarcodeUseCase,
        _searchProductsUseCase = searchProductsUseCase,
        _getRecentScansUseCase = getRecentScansUseCase,
        _saveScanUseCase = saveScanUseCase;

  MobileScannerController? _scannerController;
  MobileScannerController get scannerController {
    _scannerController ??= MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      detectionTimeoutMs: 900,
      autoZoom: true,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
    return _scannerController!;
  }

  Future<String?> extractBarcodeFromImage(String imagePath) async {
    try {
      final capture = await scannerController.analyzeImage(imagePath);
      if (capture != null && capture.barcodes.isNotEmpty) {
        for (final b in capture.barcodes) {
          final val = b.rawValue?.trim();
          if (val != null && val.isNotEmpty) return val;
        }
      }
    } catch (_) {}
    return null;
  }

  ScannerStatus _status = ScannerStatus.initial;
  ScannerStatus get status => _status;

  bool _isTorchOn = false;
  bool get isTorchOn => _isTorchOn;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _notFoundBarcode;
  String? get notFoundBarcode => _notFoundBarcode;

  Product? _scannedProduct;
  Product? get scannedProduct => _scannedProduct;

  List<Product> _recentScans = [];
  List<Product> get recentScans => _recentScans;

  List<Product> _searchResults = [];
  List<Product> get searchResults => _searchResults;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  String _lastSearchQuery = '';
  String get lastSearchQuery => _lastSearchQuery;

  Timer? _searchDebounce;

  int _selectedNavIndex = 0;
  int get selectedNavIndex => _selectedNavIndex;

  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  Future<void> initScanner() async {
    _status = ScannerStatus.scanning;
    await loadRecentScans();
  }

  Future<void> loadRecentScans() async {
    try {
      _recentScans = await _getRecentScansUseCase();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleTorch() async {
    _isTorchOn = !_isTorchOn;
    try {
      await scannerController.toggleTorch();
    } catch (_) {}
    notifyListeners();
  }

  Future<Product?> onBarcodeDetected(String barcode) async {
    if (_status == ScannerStatus.loading) return null;
    final cleanBarcode = barcode.trim();
    if (cleanBarcode.isEmpty) return null;

    _status = ScannerStatus.loading;
    _errorMessage = null;
    _notFoundBarcode = null;
    notifyListeners();

    try {
      final product = await _getProductByBarcodeUseCase(cleanBarcode);
      _scannedProduct = product;
      _status = ScannerStatus.success;
      await loadRecentScans();
      notifyListeners();
      return product;
    } on ProductNotFoundException catch (e) {
      _notFoundBarcode = e.barcode;
      _errorMessage = e.message;
      _status = ScannerStatus.error;
      notifyListeners();
      return null;
    } catch (e) {
      _notFoundBarcode = cleanBarcode;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _status = ScannerStatus.error;
      notifyListeners();
      return null;
    }
  }

  Future<Product> saveCustomLocalProduct({
    required String barcode,
    required String name,
    required String brand,
    String category = 'Local Consumer Product',
    String ingredientsText = '',
  }) async {
    final product = ProductModel.fromJson({
      'code': barcode,
      'product_name': name.trim(),
      'brands': brand.trim(),
      'categories': category.trim(),
      'ingredients_text': ingredientsText.trim(),
      'origins': barcode.startsWith('896') ? 'Local Market (Pakistan)' : 'Local Market',
    });

    if (_saveScanUseCase != null) {
      await _saveScanUseCase(product);
    }
    _scannedProduct = product;
    _notFoundBarcode = null;
    _errorMessage = null;
    _status = ScannerStatus.success;
    await loadRecentScans();
    notifyListeners();
    return product;
  }

  Future<void> searchProducts(String query) async {
    _searchDebounce?.cancel();
    final trimmed = query.trim();
    _lastSearchQuery = trimmed;

    if (trimmed.isEmpty) {
      _searchResults = [];
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    final completer = Completer<void>();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final results = await _searchProductsUseCase(trimmed);
        if (_lastSearchQuery == trimmed) {
          _searchResults = results;
        }
      } catch (e) {
        if (_lastSearchQuery == trimmed) {
          _searchResults = [];
        }
      } finally {
        if (_lastSearchQuery == trimmed) {
          _isSearching = false;
          notifyListeners();
        }
        if (!completer.isCompleted) completer.complete();
      }
    });
    return completer.future;
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    _lastSearchQuery = '';
    _searchResults = [];
    _isSearching = false;
    notifyListeners();
  }

  void resetScanner() {
    _status = ScannerStatus.scanning;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scannerController?.dispose();
    super.dispose();
  }
}
