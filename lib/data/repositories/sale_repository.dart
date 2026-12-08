import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '/models/product.dart';
import '/models/sale.dart';
import '/models/stock_conflict.dart';

/// Resultado de una venta que también actualizó el inventario.
class SaleInventoryResult {
  final Sale sale;
  final Map<String, int> stocksActualizados;

  const SaleInventoryResult({
    required this.sale,
    required this.stocksActualizados,
  });
}

/// Repositorio para guardar y consultar el historial de ventas en Firestore.
class SaleRepository {
  static const _collectionName = 'sales';
  static const _productsCollectionName = 'products';

  bool get _firebaseDisponible => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>>? get _ventasRef =>
      _firebaseDisponible
      ? FirebaseFirestore.instance.collection(_collectionName)
      : null;

  Future<List<Sale>> obtenerVentas({int limit = 100}) async {
    final ref = _ventasRef;
    if (ref == null) return [];

    try {
      final snapshot = await ref
          .orderBy('fecha', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => Sale.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error al obtener historial de ventas: $e');
      return [];
    }
  }

  Future<Sale> registrarVenta(Sale venta) async {
    final ref = _ventasRef;
    if (ref == null) return _ventaLocal(venta);

    final docRef = await ref.add(venta.toMap());
    return _conId(venta, docRef.id);
  }

  /// Registra la venta y descuenta el inventario en una sola transacción.
  ///
  /// Vuelve a leer el stock desde Firestore para evitar sobreventas cuando hay
  /// varios dispositivos vendiendo al mismo tiempo. Si algún producto no tiene
  /// suficiente inventario se lanza [StockInsuficienteException] y no se
  /// escribe nada.
  Future<SaleInventoryResult> registrarVentaConInventario({
    required Sale venta,
    required Map<String, int> cantidadesVendidas,
    required List<Product> catalogo,
    bool puedeCrearProductos = false,
  }) async {
    final productoPorId = {
      for (final producto in catalogo) producto.id: producto,
    };
    final ventasRef = _ventasRef;
    if (ventasRef == null) {
      return SaleInventoryResult(
        sale: _ventaLocal(venta),
        stocksActualizados: _stocksDesdeCatalogo(
          cantidadesVendidas,
          productoPorId,
        ),
      );
    }
    if (cantidadesVendidas.isEmpty) {
      return SaleInventoryResult(
        sale: await registrarVenta(venta),
        stocksActualizados: const {},
      );
    }

    final firestore = FirebaseFirestore.instance;
    final productosRef = firestore.collection(_productsCollectionName);

    return firestore.runTransaction<SaleInventoryResult>((transaction) async {
      final stocksActuales = <String, int>{};
      final existeDocumento = <String, bool>{};

      // Firestore exige leer todos los documentos antes de escribir.
      for (final id in cantidadesVendidas.keys) {
        final snapshot = await transaction.get(productosRef.doc(id));
        final producto = productoPorId[id];
        existeDocumento[id] = snapshot.exists;
        stocksActuales[id] = snapshot.exists
            ? (_stockDe(snapshot.data()) ?? 0)
            : (producto?.stock ?? 0);
      }

      final conflictos = <StockConflict>[];
      final noInicializados = <String>[];
      final actualizaciones = <String, Map<String, dynamic>>{};
      final stocksNuevos = <String, int>{};

      for (final entry in cantidadesVendidas.entries) {
        final producto = productoPorId[entry.key];
        if (producto == null) continue;

        final solicitado = entry.value;
        final disponible = stocksActuales[entry.key] ?? 0;

        if (solicitado > disponible) {
          conflictos.add(
            StockConflict(
              productId: producto.id,
              productName: producto.name,
              requested: solicitado,
              available: disponible < 0 ? 0 : disponible,
            ),
          );
          continue;
        }

        final nuevoStock = disponible - solicitado;
        if (existeDocumento[entry.key] == true) {
          // Los empleados solo pueden modificar `stock`, así que nunca
          // reescribimos nombre, precio ni categoría al vender.
          actualizaciones[producto.id] = {'stock': nuevoStock};
        } else if (puedeCrearProductos) {
          actualizaciones[producto.id] = producto
              .copyWith(stock: nuevoStock)
              .toMap();
        } else {
          noInicializados.add(producto.name);
          continue;
        }
        stocksNuevos[producto.id] = nuevoStock;
      }

      if (conflictos.isNotEmpty) {
        throw StockInsuficienteException(conflictos);
      }
      if (noInicializados.isNotEmpty) {
        throw InventarioNoInicializadoException(noInicializados);
      }

      final ventaRef = ventasRef.doc();
      transaction.set(ventaRef, venta.toMap());

      for (final entry in actualizaciones.entries) {
        transaction.set(
          productosRef.doc(entry.key),
          entry.value,
          SetOptions(merge: true),
        );
      }

      return SaleInventoryResult(
        sale: _conId(venta, ventaRef.id),
        stocksActualizados: stocksNuevos,
      );
    });
  }

  Map<String, int> _stocksDesdeCatalogo(
    Map<String, int> cantidades,
    Map<String, Product> productoPorId,
  ) {
    final stocks = <String, int>{};
    for (final entry in cantidades.entries) {
      final producto = productoPorId[entry.key];
      if (producto == null) continue;
      stocks[entry.key] = (producto.stock - entry.value).clamp(0, 999999);
    }
    return stocks;
  }

  Sale _ventaLocal(Sale venta) {
    final localId = venta.id.isEmpty
        ? 'sale-${DateTime.now().millisecondsSinceEpoch}'
        : venta.id;
    return _conId(venta, localId);
  }

  Sale _conId(Sale venta, String id) {
    return Sale(
      id: id,
      total: venta.total,
      itemCount: venta.itemCount,
      items: venta.items,
      createdAt: venta.createdAt,
      sellerId: venta.sellerId,
      sellerEmail: venta.sellerEmail,
      sellerName: venta.sellerName,
    );
  }

  int? _stockDe(Map<String, dynamic>? data) {
    if (data == null) return null;
    final raw = data['stock'] ?? data['inventario'] ?? data['cantidad'];
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '');
  }
}
