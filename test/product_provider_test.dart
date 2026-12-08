import 'package:flutter_test/flutter_test.dart';

import 'package:tlapaleria_app/data/repositories/product_repository.dart';
import 'package:tlapaleria_app/features/cart/cart_provider.dart';
import 'package:tlapaleria_app/features/catalog/product_provider.dart';
import 'package:tlapaleria_app/models/product.dart';

class _FakeProductRepository extends ProductRepository {
  Product? eliminado;

  @override
  Future<void> eliminarProducto(Product producto) async {
    eliminado = producto;
  }
}

void main() {
  group('ProductProvider.deleteProduct', () {
    test('quita el producto del catálogo y llama al repositorio', () async {
      final repository = _FakeProductRepository();
      final provider = ProductProvider(repository: repository);
      final target = provider.products.first;

      await provider.deleteProduct(target);

      expect(repository.eliminado?.id, target.id);
      expect(
        provider.products.any((product) => product.id == target.id),
        isFalse,
      );
      expect(provider.products.length, greaterThan(0));
    });
  });

  group('ProductProvider.validateSale', () {
    test('detecta cantidades por encima del stock', () {
      final provider = ProductProvider();
      final target = provider.products.first;

      final conflicts = provider.validateSale([
        CartItem(product: target, quantity: target.stock + 1),
      ]);

      expect(conflicts, hasLength(1));
      expect(conflicts.single.productId, target.id);
      expect(conflicts.single.available, target.stock);
      expect(conflicts.single.requested, target.stock + 1);
    });

    test('no reporta conflicto si hay existencias suficientes', () {
      final provider = ProductProvider();
      final target = provider.products.first;

      final conflicts = provider.validateSale([
        CartItem(product: target, quantity: 1),
      ]);

      expect(conflicts, isEmpty);
    });

    test('marca como conflicto un producto que ya no está en el catálogo', () {
      final provider = ProductProvider();
      const eliminado = Product(
        id: 'no-existe',
        name: 'Producto eliminado',
        price: 10,
        category: 'Pruebas',
        description: '',
        image: '',
        stock: 10,
      );

      final conflicts = provider.validateSale([
        CartItem(product: eliminado, quantity: 1),
      ]);

      expect(conflicts, hasLength(1));
      expect(conflicts.single.available, 0);
    });
  });
}
