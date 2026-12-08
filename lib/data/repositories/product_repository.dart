import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;

import '/models/product.dart';
import '../local/products_data.dart';

/// Repositorio de productos siguiendo la lógica de Vivero+:
/// carga primero el catálogo semilla local (`products_seed.json`) y lo fusiona
/// con los documentos remotos de Cloud Firestore (`products`).
class ProductRepository {
  static const _seedAssetPath = 'assets/data/products_seed.json';
  static const _collectionName = 'products';

  bool get _firebaseDisponible => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>>? get _productosRef =>
      _firebaseDisponible
      ? FirebaseFirestore.instance.collection(_collectionName)
      : null;

  Future<List<Product>> getProducts() => obtenerProductos();

  /// Obtiene los productos locales y los combina por clave normalizada con los
  /// documentos de Firestore, priorizando los datos remotos (incluyendo stock).
  ///
  /// La fusión es por campo: un documento remoto parcial (por ejemplo, solo
  /// `stock` y `nombre` para un producto semilla) conserva los datos locales
  /// que no vengan en Firestore.
  Future<List<Product>> obtenerProductos() async {
    final porClave = <String, Product>{};
    final porId = <String, Product>{};

    for (final producto in await obtenerProductosLocales()) {
      porClave[_clave(producto.name)] = producto;
      porId[producto.id] = producto;
    }

    final ref = _productosRef;
    if (ref != null) {
      try {
        final snapshot = await ref.get();
        for (final doc in snapshot.docs) {
          final data = doc.data();
          final nombreRemoto =
              ((data['nombre'] ?? data['name']) as String?)?.trim() ?? '';
          final local = porId[doc.id] ?? porClave[_clave(nombreRemoto)];

          // Los productos semilla se eliminan con un documento "tombstone"
          // para que no vuelvan a aparecer al recargar el catálogo local.
          if (data['eliminado'] == true) {
            if (local != null) {
              porClave.remove(_clave(local.name));
              porId.remove(local.id);
            }
            if (nombreRemoto.isNotEmpty) {
              porClave.remove(_clave(nombreRemoto));
            }
            porId.remove(doc.id);
            continue;
          }

          final remoto = Product.fromMap(doc.id, data, esLocal: false);
          final fusionado = local == null
              ? remoto
              : local.copyWith(
                  id: doc.id,
                  name: nombreRemoto.isEmpty ? local.name : remoto.name,
                  price: _tieneAlgunCampo(data, const ['precio', 'price'])
                      ? remoto.price
                      : local.price,
                  category:
                      _tieneAlgunCampo(data, const ['categoria', 'category'])
                      ? remoto.category
                      : local.category,
                  description:
                      _tieneAlgunCampo(data, const [
                        'descripcion',
                        'description',
                      ])
                      ? remoto.description
                      : local.description,
                  image: _tieneAlgunCampo(data, const ['rutaImagen', 'image'])
                      ? remoto.image
                      : local.image,
                  stock: _stockDe(data) ?? local.stock,
                  esLocal: false,
                );

          if (local != null) {
            porClave.remove(_clave(local.name));
            if (local.id != fusionado.id) porId.remove(local.id);
          }
          porClave[_clave(fusionado.name)] = fusionado;
          porId[fusionado.id] = fusionado;
        }
      } catch (e) {
        debugPrint('No se pudo sincronizar catálogo con Firestore: $e');
      }
    }

    return porClave.values.toList();
  }

  /// Crea en Firestore los documentos de los productos semilla que todavía no
  /// existen en la nube. Solo debe invocarse con una sesión de administrador.
  Future<int> sembrarProductosFaltantes(List<Product> productos) async {
    final ref = _productosRef;
    if (ref == null || productos.isEmpty) return 0;

    final faltantes = <Product>[];
    for (final producto in productos) {
      if (!producto.esLocal) continue;
      final doc = await ref.doc(producto.id).get();
      if (!doc.exists) faltantes.add(producto);
    }

    if (faltantes.isEmpty) return 0;

    final batch = FirebaseFirestore.instance.batch();
    for (final producto in faltantes) {
      batch.set(ref.doc(producto.id), producto.toMap());
    }
    await batch.commit();
    return faltantes.length;
  }

  /// Crea un nuevo producto en Firestore (solo administrador).
  Future<Product> crearProducto(Product producto) async {
    final ref = _productosRef;
    if (ref == null) {
      final localId = producto.id.isEmpty
          ? 'prod-${DateTime.now().millisecondsSinceEpoch}'
          : producto.id;
      return producto.copyWith(id: localId, esLocal: true);
    }

    final docRef = producto.id.trim().isEmpty
        ? ref.doc()
        : ref.doc(producto.id.trim());
    await docRef.set(producto.toMap());
    return producto.copyWith(id: docRef.id, esLocal: false);
  }

  /// Actualiza un producto existente en Firestore (solo administrador).
  Future<Product> actualizarProducto(Product producto) async {
    final ref = _productosRef;
    if (ref == null) return producto;

    await ref.doc(producto.id).set(producto.toMap(), SetOptions(merge: true));
    return producto.copyWith(esLocal: false);
  }

  /// Actualiza únicamente la cantidad de inventario (stock) de un producto.
  Future<void> actualizarStock(
    String id,
    int nuevoStock, {
    Product? fallbackProduct,
  }) async {
    final safeStock = nuevoStock < 0 ? 0 : nuevoStock;
    final ref = _productosRef;
    if (ref == null) return;

    final docRef = ref.doc(id);
    if (fallbackProduct != null && fallbackProduct.esLocal) {
      await docRef.set(
        fallbackProduct.copyWith(stock: safeStock).toMap(),
        SetOptions(merge: true),
      );
      return;
    }

    await docRef.set({'stock': safeStock}, SetOptions(merge: true));
  }

  /// Descuenta en Firestore el inventario vendido tras cobrar una venta.
  ///
  /// Solo se escribe el campo `stock` para que las reglas permitan a los
  /// empleados disminuir inventario sin poder modificar precios ni datos del
  /// producto. Se usa `FieldValue.increment` para no pisar ventas hechas desde
  /// otros dispositivos mientras esta escritura estuvo en cola.
  ///
  /// La validación atómica principal se hace en `SaleRepository`; este método
  /// es el respaldo cuando la transacción no pudo ejecutarse (por ejemplo, sin
  /// conexión).
  Future<void> descontarStockBatch(
    Map<String, int> cantidadesVendidas,
    List<Product> catalogoActual,
  ) async {
    final ref = _productosRef;
    if (ref == null || cantidadesVendidas.isEmpty) return;

    final idsValidos = {for (final producto in catalogoActual) producto.id};
    final batch = FirebaseFirestore.instance.batch();
    for (final entry in cantidadesVendidas.entries) {
      if (!idsValidos.contains(entry.key) || entry.value <= 0) continue;
      batch.set(ref.doc(entry.key), {
        'stock': FieldValue.increment(-entry.value),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  /// Elimina un producto del catálogo.
  ///
  /// Los productos remotos se borran directamente. Si el producto viene de la
  /// semilla local (o conserva el nombre de un producto semilla), se marca un
  /// documento `eliminado: true` en Firestore para que la fusión no lo vuelva a
  /// mostrar al recargar `assets/data/products_seed.json`.
  Future<void> eliminarProducto(Product producto) async {
    final ref = _productosRef;
    if (ref == null) return;

    final semilla = await obtenerProductosLocales();
    final coincideSemilla = semilla.any(
      (local) => _clave(local.name) == _clave(producto.name),
    );

    final docRef = ref.doc(producto.id);
    if (producto.esLocal || coincideSemilla) {
      await docRef.set({
        'nombre': producto.name,
        'eliminado': true,
        'actualizadoEn': DateTime.now().toUtc().toIso8601String(),
      }, SetOptions(merge: true));
      return;
    }

    await docRef.delete();
  }

  /// Carga los productos base desde `assets/data/products_seed.json`.
  Future<List<Product>> obtenerProductosLocales() async {
    try {
      final texto = await rootBundle.loadString(_seedAssetPath);
      final datos = json.decode(texto) as List<dynamic>;
      return datos.asMap().entries.map((entrada) {
        final mapa = Map<String, dynamic>.from(entrada.value as Map);
        final id =
            (mapa['id'] as String?) ??
            (mapa['nombre'] as String?) ??
            'producto-${entrada.key}';
        return Product.fromMap(id, mapa, esLocal: true);
      }).toList();
    } catch (e) {
      debugPrint('Usando respaldo estático de productos: $e');
      return ProductsData.products;
    }
  }

  String _clave(String nombre) => nombre
      .trim()
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u')
      .replaceAll('ñ', 'n');

  bool _tieneAlgunCampo(Map<String, dynamic> data, List<String> campos) =>
      campos.any(data.containsKey);

  int? _stockDe(Map<String, dynamic> data) {
    final raw = data['stock'] ?? data['inventario'] ?? data['cantidad'];
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '');
  }
}
