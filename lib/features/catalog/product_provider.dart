import 'package:flutter/foundation.dart';

import '/data/local/products_data.dart';
import '/data/repositories/product_repository.dart';
import '/features/cart/cart_provider.dart';
import '/models/product.dart';

/// Estado compartido del catálogo e inventario de productos.
class ProductProvider extends ChangeNotifier {
  final ProductRepository _repository;

  List<Product> _products = List<Product>.from(ProductsData.products);
  bool _isLoading = false;
  String? _error;

  ProductProvider({ProductRepository? repository})
    : _repository = repository ?? ProductRepository();

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<String> get categories => [
    'Todos',
    ..._products.map((p) => p.category).toSet(),
  ];

  Product? findById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Future<void> loadProducts({bool showLoading = false}) async {
    if (showLoading) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final loaded = await _repository.obtenerProductos();
      _products = loaded;
      _error = null;
    } catch (e) {
      _error = 'No se pudo cargar el catálogo.';
      debugPrint('Error cargando productos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Product> addProduct(Product product) async {
    final created = await _repository.crearProducto(product);
    _products = [..._products, created];
    notifyListeners();
    return created;
  }

  Future<Product> updateProduct(Product product) async {
    final updated = await _repository.actualizarProducto(product);
    final idx = _products.indexWhere((p) => p.id == updated.id);
    if (idx >= 0) {
      final copy = List<Product>.from(_products);
      copy[idx] = updated;
      _products = copy;
    } else {
      _products = [..._products, updated];
    }
    notifyListeners();
    return updated;
  }

  Future<void> deleteProduct(Product product) async {
    await _repository.eliminarProducto(product);
    _products = _products.where((p) => p.id != product.id).toList();
    notifyListeners();
  }

  Future<void> updateStock(Product product, int newStock) async {
    final safeStock = newStock < 0 ? 0 : newStock;
    await _repository.actualizarStock(
      product.id,
      safeStock,
      fallbackProduct: product,
    );
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      final copy = List<Product>.from(_products);
      copy[idx] = copy[idx].copyWith(stock: safeStock, esLocal: false);
      _products = copy;
      notifyListeners();
    }
  }

  Future<void> applySaleStockChanges(List<CartItem> soldItems) async {
    if (soldItems.isEmpty) return;

    final quantities = <String, int>{};
    for (final item in soldItems) {
      quantities[item.product.id] =
          (quantities[item.product.id] ?? 0) + item.quantity;
    }

    final snapshot = List<Product>.from(_products);
    final updated = _products.map((product) {
      final sold = quantities[product.id];
      if (sold == null) return product;
      return product.copyWith(stock: (product.stock - sold).clamp(0, 999999));
    }).toList();

    _products = updated;
    notifyListeners();

    try {
      await _repository.descontarStockBatch(quantities, snapshot);
    } catch (e) {
      debugPrint('No se pudo sincronizar descuento de inventario: $e');
    }
  }
}
