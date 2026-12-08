/// Conflicto entre la cantidad solicitada y el inventario disponible.
class StockConflict {
  final String productId;
  final String productName;
  final int requested;
  final int available;

  const StockConflict({
    required this.productId,
    required this.productName,
    required this.requested,
    required this.available,
  });

  int get missing => requested - available;

  String get description =>
      '$productName (solicitado: $requested, disponible: $available)';
}

/// Se lanza cuando una venta intenta vender más unidades de las que hay.
class StockInsuficienteException implements Exception {
  final List<StockConflict> conflicts;

  const StockInsuficienteException(this.conflicts);

  String get detalle => conflicts.map((c) => c.description).join(', ');

  @override
  String toString() => 'Stock insuficiente: $detalle';
}

/// Se lanza cuando un producto aún no tiene documento de inventario en la nube.
class InventarioNoInicializadoException implements Exception {
  final List<String> productNames;

  const InventarioNoInicializadoException(this.productNames);

  String get detalle => productNames.join(', ');

  @override
  String toString() => 'Inventario no inicializado: $detalle';
}
