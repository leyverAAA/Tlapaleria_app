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
  Future<List<Product>> obtenerProductos() async {
    final porClave = <String, Product>{};

    for (final producto in await obtenerProductosLocales()) {
      porClave[_clave(producto.name)] = producto;
    }

    final ref = _productosRef;
    if (ref != null) {
      try {
        final snapshot = await ref.orderBy('nombre').get();
        for (final doc in snapshot.docs) {
          final remoto = Product.fromMap(doc.id, doc.data(), esLocal: false);
          porClave[_clave(remoto.name)] = remoto;
        }
      } catch (e) {
        debugPrint('No se pudo sincronizar catálogo con Firestore: $e');
      }
    }

    return porClave.values.toList();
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
  Future<void> descontarStockBatch(
    Map<String, int> cantidadesVendidas,
    List<Product> catalogoActual,
  ) async {
    final ref = _productosRef;
    if (ref == null || cantidadesVendidas.isEmpty) return;

    final batch = FirebaseFirestore.instance.batch();
    for (final entry in cantidadesVendidas.entries) {
      final producto = catalogoActual.where((p) => p.id == entry.key).firstOrNull;
      if (producto == null) continue;
      final nuevoStock = (producto.stock - entry.value).clamp(0, 999999);
      final docRef = ref.doc(producto.id);
      if (producto.esLocal) {
        batch.set(
          docRef,
          producto.copyWith(stock: nuevoStock).toMap(),
          SetOptions(merge: true),
        );
      } else {
        batch.set(docRef, {'stock': nuevoStock}, SetOptions(merge: true));
      }
    }
    await batch.commit();
  }

  /// Elimina un producto remoto de Firestore.
  Future<void> eliminarProducto(String id) async {
    final ref = _productosRef;
    if (ref == null) return;
    await ref.doc(id).delete();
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
}
