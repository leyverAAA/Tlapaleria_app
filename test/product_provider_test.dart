import 'package:flutter_test/flutter_test.dart';

import 'package:tlapaleria_app/data/repositories/product_repository.dart';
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
}
