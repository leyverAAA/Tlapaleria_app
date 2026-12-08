import 'package:flutter/foundation.dart';

import '/data/local/products_data.dart';
import '/data/repositories/product_repository.dart';
import '/features/cart/cart_provider.dart';
import '/models/product.dart';
import '/models/stock_conflict.dart';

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

  /// Crea en Firestore los documentos de inventario de los productos semilla
  /// que aún no existen. Solo debe llamarse con una sesión de administrador.
  Future<void> seedRemoteCatalog() async {
    final pendientes = _products.where((product) => product.esLocal).toList();
    if (pendientes.isEmpty) return;

    try {
      final creados = await _repository.sembrarProductosFaltantes(pendientes);
      if (creados > 0) {
        await loadProducts();
      }
    } catch (e) {
      debugPrint('No se pudo inicializar el inventario en Firestore: $e');
    }
  }

  /// Comprueba, contra el catálogo actual, que la venta no exceda el stock.
  List<StockConflict> validateSale(Iterable<CartItem> items) {
    final conflictos = <StockConflict>[];

    for (final item in items) {
      final actual = findById(item.product.id);
      final disponible = actual == null
          ? 0
          : (actual.stock < 0 ? 0 : actual.stock);
      final solicitado = item.quantity;

      if (actual == null || solicitado > disponible) {
        conflictos.add(
          StockConflict(
            productId: item.product.id,
            productName: actual?.name ?? item.product.name,
            requested: solicitado,
            available: disponible,
          ),
        );
      }
    }

    return conflictos;
  }

  /// Actualiza el catálogo en memoria con el stock exacto devuelto por una
  /// venta atómica (evita diferencias cuando otro dispositivo vendió antes).
  void applyExternalStockUpdates(Map<String, int> stocksActualizados) {
    if (stocksActualizados.isEmpty) return;

    var changed = false;
    final updated = _products.map((product) {
      final nuevo = stocksActualizados[product.id];
      if (nuevo == null || product.stock == nuevo) return product;
      changed = true;
      return product.copyWith(stock: nuevo.clamp(0, 999999));
    }).toList();

    if (changed) {
      _products = updated;
      notifyListeners();
    }
  }

  /// Actualiza el catálogo en memoria después de una venta cobrada.
  ///
  /// Por defecto también sincroniza el stock con Firestore. Cuando la venta ya
  /// descontó el inventario dentro de su transacción, se llama con
  /// [sincronizarNube] en `false` para no descontar dos veces.
  Future<void> applySaleStockChanges(
    List<CartItem> soldItems, {
    bool sincronizarNube = true,
  }) async {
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

    if (!sincronizarNube) return;

    try {
      await _repository.descontarStockBatch(quantities, snapshot);
    } catch (e) {
      debugPrint('No se pudo sincronizar descuento de inventario: $e');
    }
  }
}
