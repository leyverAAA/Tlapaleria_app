import 'package:material_ui/material_ui.dart';

import '/models/product.dart';

/// Resultado de intentar agregar una unidad al carrito.
enum CartAddResult { added, outOfStock, limitReached }

class CartItem {
  Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get subtotal => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);

  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get total =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  bool get isEmpty => _items.isEmpty;

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  /// Agrega una unidad respetando el inventario disponible del producto.
  ///
  /// El [product] debe ser la versión más reciente del catálogo (no una copia
  /// vieja del carrito), porque de él se toma el stock máximo permitido.
  CartAddResult add(Product product) {
    final available = product.stock < 0 ? 0 : product.stock;
    final existing = _items[product.id];

    if (available <= 0) {
      return CartAddResult.outOfStock;
    }

    if (existing != null) {
      if (existing.quantity >= available) {
        existing.product = product;
        return CartAddResult.limitReached;
      }
      existing.product = product;
      existing.quantity++;
      notifyListeners();
      return CartAddResult.added;
    }

    _items[product.id] = CartItem(product: product);
    notifyListeners();
    return CartAddResult.added;
  }

  void decrease(Product product) {
    final item = _items[product.id];
    if (item == null) return;
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(product.id);
    }
    notifyListeners();
  }

  void remove(Product product) {
    _items.remove(product.id);
    notifyListeners();
  }

  /// Actualiza las copias de producto guardadas en la venta y ajusta las
  /// cantidades para que nunca superen el inventario actual.
  void refreshItems(Iterable<Product> catalogo) {
    final porId = {for (final product in catalogo) product.id: product};
    var changed = false;

    for (final id in _items.keys.toList()) {
      final item = _items[id]!;
      final actual = porId[id];
      if (actual == null) continue;

      final max = actual.stock < 0 ? 0 : actual.stock;
      final nuevaCantidad = item.quantity > max ? max : item.quantity;

      if (actual != item.product || nuevaCantidad != item.quantity) {
        item.product = actual;
        item.quantity = nuevaCantidad;
        changed = true;
      }

      if (item.quantity <= 0) {
        _items.remove(id);
        changed = true;
      }
    }

    if (changed) notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
