import 'package:flutter_test/flutter_test.dart';

import 'package:tlapaleria_app/data/repositories/sale_repository.dart';
import 'package:tlapaleria_app/features/cart/cart_provider.dart';
import 'package:tlapaleria_app/features/sales/sales_provider.dart';
import 'package:tlapaleria_app/models/product.dart';
import 'package:tlapaleria_app/models/sale.dart';

const Product _product = Product(
  id: 'test',
  name: 'Producto de prueba',
  price: 10.0,
  category: 'Pruebas',
  description: 'Producto para probar la venta.',
  image: 'assets/images/Logo.png',
  stock: 5,
);

class _FailingSaleRepository extends SaleRepository {
  @override
  Future<Sale> registrarVenta(Sale venta) async {
    throw Exception('sin conexión');
  }
}

void main() {
  test('marca la venta como local si no se pudo guardar en la nube', () async {
    final provider = SalesProvider(repository: _FailingSaleRepository());

    final sale = await provider.recordSale(
      items: [CartItem(product: _product)],
      total: 10,
    );

    expect(provider.lastSalePersisted, isFalse);
    expect(sale.id, startsWith('local-'));
    expect(provider.sales, hasLength(1));
    expect(provider.sales.single.id, sale.id);
  });

  test('con catálogo devuelve el stock actualizado', () async {
    final provider = SalesProvider(repository: SaleRepository());

    final sale = await provider.recordSale(
      items: [CartItem(product: _product, quantity: 2)],
      total: 20,
      catalogo: const [_product],
    );

    expect(sale.id, isNotEmpty);
    expect(provider.lastSaleAppliedInventory, isTrue);
    expect(provider.lastSaleStockUpdates[_product.id], 3);
  });
}
