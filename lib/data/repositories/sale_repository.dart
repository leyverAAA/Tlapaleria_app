import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '/models/sale.dart';

/// Repositorio para guardar y consultar el historial de ventas en Firestore.
class SaleRepository {
  static const _collectionName = 'sales';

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
    if (ref == null) {
      final localId = venta.id.isEmpty
          ? 'sale-${DateTime.now().millisecondsSinceEpoch}'
          : venta.id;
      return Sale(
        id: localId,
        total: venta.total,
        itemCount: venta.itemCount,
        items: venta.items,
        createdAt: venta.createdAt,
        sellerId: venta.sellerId,
        sellerEmail: venta.sellerEmail,
        sellerName: venta.sellerName,
      );
    }

    final docRef = await ref.add(venta.toMap());
    return Sale(
      id: docRef.id,
      total: venta.total,
      itemCount: venta.itemCount,
      items: venta.items,
      createdAt: venta.createdAt,
      sellerId: venta.sellerId,
      sellerEmail: venta.sellerEmail,
      sellerName: venta.sellerName,
    );
  }
}
