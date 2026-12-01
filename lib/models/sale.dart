/// Artículo individual incluido dentro de una venta registrada.
class SaleItem {
  final String productId;
  final String productName;
  final double unitPrice;
  final int quantity;

  const SaleItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  });

  double get subtotal => unitPrice * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productoId': productId,
      'nombre': productName,
      'precioUnitario': unitPrice,
      'cantidad': quantity,
      'subtotal': subtotal,
    };
  }

  factory SaleItem.fromMap(Map<String, dynamic> data) {
    return SaleItem(
      productId: (data['productoId'] ?? data['productId'] ?? '') as String,
      productName:
          (data['nombre'] ?? data['productName'] ?? 'Producto') as String,
      unitPrice:
          ((data['precioUnitario'] ?? data['unitPrice']) as num?)?.toDouble() ??
          0.0,
      quantity: ((data['cantidad'] ?? data['quantity']) as num?)?.toInt() ?? 1,
    );
  }
}

/// Venta registrada en mostrador para el historial diario.
class Sale {
  final String id;
  final double total;
  final int itemCount;
  final List<SaleItem> items;
  final DateTime createdAt;
  final String sellerId;
  final String sellerEmail;
  final String sellerName;

  const Sale({
    required this.id,
    required this.total,
    required this.itemCount,
    required this.items,
    required this.createdAt,
    this.sellerId = '',
    this.sellerEmail = '',
    this.sellerName = '',
  });

  /// Clave de día local (`YYYY-MM-DD`) para agrupar el historial por día.
  String get dayKey {
    final local = createdAt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Map<String, dynamic> toMap() {
    return {
      'total': total,
      'cantidadArticulos': itemCount,
      'items': items.map((item) => item.toMap()).toList(),
      'fecha': createdAt.toUtc().toIso8601String(),
      'dia': dayKey,
      'vendedorId': sellerId,
      'vendedorCorreo': sellerEmail,
      'vendedorNombre': sellerName,
    };
  }

  factory Sale.fromMap(String id, Map<String, dynamic> data) {
    final rawItems = (data['items'] as List<dynamic>?) ?? const [];
    final items = rawItems
        .map((e) => SaleItem.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    DateTime createdAt = DateTime.now();
    final rawDate = data['fecha'] ?? data['createdAt'];
    if (rawDate is DateTime) {
      createdAt = rawDate;
    } else if (rawDate is String) {
      createdAt = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else if (rawDate is int) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(rawDate);
    } else if (rawDate != null) {
      // Compatibilidad con Timestamp de Firestore sin acoplar el modelo.
      try {
        final dynamic ts = rawDate;
        final dt = ts.toDate();
        if (dt is DateTime) createdAt = dt;
      } catch (_) {}
    }

    final parsedCount =
        ((data['cantidadArticulos'] ?? data['itemCount']) as num?)?.toInt();

    return Sale(
      id: id,
      total: (data['total'] as num?)?.toDouble() ?? 0.0,
      itemCount:
          parsedCount ?? items.fold(0, (sum, item) => sum + item.quantity),
      items: items,
      createdAt: createdAt.toLocal(),
      sellerId: (data['vendedorId'] ?? data['sellerId'] ?? '') as String,
      sellerEmail:
          (data['vendedorCorreo'] ?? data['sellerEmail'] ?? '') as String,
      sellerName:
          (data['vendedorNombre'] ?? data['sellerName'] ?? '') as String,
    );
  }
}
