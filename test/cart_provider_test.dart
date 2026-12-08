import 'package:flutter_test/flutter_test.dart';

import 'package:tlapaleria_app/features/cart/cart_provider.dart';
import 'package:tlapaleria_app/models/product.dart';

const Product _product = Product(
  id: 'test',
  name: 'Producto de prueba',
  price: 10.0,
  category: 'Pruebas',
  description: 'Producto para probar el carrito.',
  image: 'assets/images/Logo.png',
  stock: 5,
);

void main() {
  group('CartProvider', () {
    test('agrega productos y calcula el total', () {
      final cart = CartProvider();

      cart.add(_product);
      cart.add(_product);

      expect(cart.items.length, 1);
      expect(cart.itemCount, 2);
      expect(cart.total, 20.0);
    });

    test('decrementa y elimina el producto al llegar a cero', () {
      final cart = CartProvider();

      cart.add(_product);
      cart.decrease(_product);

      expect(cart.items, isEmpty);
      expect(cart.itemCount, 0);
      expect(cart.total, 0.0);
    });

    test('remove y clear dejan la venta vacía', () {
      final cart = CartProvider();

      cart.add(_product);
      cart.remove(_product);

      expect(cart.items, isEmpty);

      cart.add(_product);
      cart.clear();

      expect(cart.items, isEmpty);
      expect(cart.total, 0.0);
    });

    test('no permite superar el stock disponible', () {
      final cart = CartProvider();

      for (var i = 0; i < 5; i++) {
        expect(cart.add(_product), CartAddResult.added);
      }

      expect(cart.add(_product), CartAddResult.limitReached);
      expect(cart.itemCount, 5);
    });

    test('no permite agregar productos sin stock', () {
      final cart = CartProvider();
      final agotado = _product.copyWith(stock: 0);

      expect(cart.add(agotado), CartAddResult.outOfStock);
      expect(cart.items, isEmpty);
    });

    test('refreshItems ajusta cantidades al inventario actual', () {
      final cart = CartProvider();

      cart.add(_product);
      cart.add(_product);
      cart.refreshItems([_product.copyWith(stock: 1)]);

      expect(cart.itemCount, 1);
    });
  });

  group('Product model', () {
    test('toMap y fromMap conservan campos y esLocal', () {
      final mapped = Product.fromMap('99', {
        'nombre': 'Brocha 2"',
        'precio': 42,
        'categoria': 'Pinturas',
        'descripcion': 'Brocha de cerda natural.',
        'rutaImagen': 'https://example.com/brocha.jpg',
      }, esLocal: true);

      expect(mapped.id, '99');
      expect(mapped.name, 'Brocha 2"');
      expect(mapped.price, 42.0);
      expect(mapped.category, 'Pinturas');
      expect(mapped.image, 'https://example.com/brocha.jpg');
      expect(mapped.esLocal, isTrue);
      expect(mapped.precioTexto, '\$42.00');
      expect(mapped.toMap()['nombre'], 'Brocha 2"');
    });
  });
}
