import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter/foundation.dart';

import '/data/repositories/sale_repository.dart';
import '/features/cart/cart_provider.dart';
import '/models/app_user.dart';
import '/models/product.dart';
import '/models/sale.dart';
import '/models/stock_conflict.dart';

/// Resumen acumulado de ventas para un día específico.
class DailySalesSummary {
  final String dayKey;
  final DateTime date;
  final List<Sale> sales;

  const DailySalesSummary({
    required this.dayKey,
    required this.date,
    required this.sales,
  });

  double get totalAmount => sales.fold(0.0, (sum, sale) => sum + sale.total);

  int get totalTickets => sales.length;

  int get totalItems => sales.fold(0, (sum, sale) => sum + sale.itemCount);
}

/// Estado compartido del historial de ventas por día.
class SalesProvider extends ChangeNotifier {
  final SaleRepository _repository;

  List<Sale> _sales = [];
  bool _isLoading = false;
  bool _lastSalePersisted = true;
  bool _lastSaleAppliedInventory = false;
  Map<String, int> _lastSaleStockUpdates = const {};
  String? _error;

  SalesProvider({SaleRepository? repository, List<Sale>? initialSales})
    : _repository = repository ?? SaleRepository(),
      _sales = List<Sale>.from(initialSales ?? const []);

  List<Sale> get sales => List.unmodifiable(_sales);
  bool get isLoading => _isLoading;
  bool get lastSalePersisted => _lastSalePersisted;

  /// `true` cuando la última venta descontó el stock dentro de su transacción.
  bool get lastSaleAppliedInventory => _lastSaleAppliedInventory;

  /// Nuevo stock exacto devuelto por la transacción de la última venta.
  Map<String, int> get lastSaleStockUpdates => _lastSaleStockUpdates;
  String? get error => _error;

  /// Agrupa las ventas por día (`YYYY-MM-DD`) ordenadas del más reciente al más antiguo.
  List<DailySalesSummary> get dailySummaries {
    final grouped = <String, List<Sale>>{};
    for (final sale in _sales) {
      grouped.putIfAbsent(sale.dayKey, () => []).add(sale);
    }

    final summaries = grouped.entries.map((entry) {
      final daySales = List<Sale>.from(entry.value)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final firstDate = daySales.first.createdAt.toLocal();
      return DailySalesSummary(
        dayKey: entry.key,
        date: DateTime(firstDate.year, firstDate.month, firstDate.day),
        sales: daySales,
      );
    }).toList();

    summaries.sort((a, b) => b.date.compareTo(a.date));
    return summaries;
  }

  DailySalesSummary? get todaySummary {
    final now = DateTime.now();
    final key =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    for (final summary in dailySummaries) {
      if (summary.dayKey == key) return summary;
    }
    return null;
  }

  double get todayTotal => todaySummary?.totalAmount ?? 0.0;
  int get todayCount => todaySummary?.totalTickets ?? 0;

  Future<void> loadSales() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final remote = await _repository.obtenerVentas();
      if (remote.isNotEmpty) {
        _sales = remote;
      }
    } catch (e) {
      _error = 'No se pudo cargar el historial de ventas.';
      debugPrint('Error cargando ventas: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registra una venta.
  ///
  /// Si se pasa [catalogo], la venta y el descuento de inventario se guardan de
  /// forma atómica. Se lanza [StockInsuficienteException] si algún producto ya
  /// no tiene existencias y [InventarioNoInicializadoException] si falta el
  /// documento de inventario en la nube.
  Future<Sale> recordSale({
    required List<CartItem> items,
    required double total,
    AppUser? seller,
    List<Product>? catalogo,
  }) async {
    final saleItems = items
        .map(
          (item) => SaleItem(
            productId: item.product.id,
            productName: item.product.name,
            unitPrice: item.product.price,
            quantity: item.quantity,
          ),
        )
        .toList();

    final draft = Sale(
      id: '',
      total: total,
      itemCount: items.fold(0, (sum, item) => sum + item.quantity),
      items: saleItems,
      createdAt: DateTime.now(),
      sellerId: seller?.uid ?? '',
      sellerEmail: seller?.email ?? '',
      sellerName: seller?.name ?? 'Mostrador',
    );

    final cantidades = <String, int>{};
    for (final item in items) {
      cantidades[item.product.id] =
          (cantidades[item.product.id] ?? 0) + item.quantity;
    }

    Sale saved;
    _lastSalePersisted = true;
    _lastSaleAppliedInventory = false;
    _lastSaleStockUpdates = const {};
    try {
      if (catalogo != null) {
        final result = await _repository.registrarVentaConInventario(
          venta: draft,
          cantidadesVendidas: cantidades,
          catalogo: catalogo,
          puedeCrearProductos: seller?.isAdmin ?? false,
        );
        saved = result.sale;
        _lastSaleStockUpdates = Map<String, int>.from(
          result.stocksActualizados,
        );
        _lastSaleAppliedInventory = true;
      } else {
        saved = await _repository.registrarVenta(draft);
      }
    } on StockInsuficienteException {
      rethrow;
    } on InventarioNoInicializadoException {
      rethrow;
    } on FirebaseException catch (e) {
      // Errores de permisos o sesión no deben convertirse en ventas locales:
      // ocultarían un problema de configuración del inventario.
      if (e.code == 'permission-denied' || e.code == 'unauthenticated') {
        rethrow;
      }
      _lastSalePersisted = false;
      saved = await _fallbackLocal(draft);
    } catch (e) {
      _lastSalePersisted = false;
      saved = await _fallbackLocal(draft);
    }

    _sales = [saved, ..._sales];
    notifyListeners();
    return saved;
  }

  Future<Sale> _fallbackLocal(Sale draft) async {
    debugPrint('Guardando venta localmente tras error de red');
    try {
      return await _repository.registrarVenta(draft);
    } catch (e) {
      debugPrint('No se pudo guardar la venta en Firestore: $e');
      return Sale(
        id: 'local-${DateTime.now().millisecondsSinceEpoch}',
        total: draft.total,
        itemCount: draft.itemCount,
        items: draft.items,
        createdAt: draft.createdAt,
        sellerId: draft.sellerId,
        sellerEmail: draft.sellerEmail,
        sellerName: draft.sellerName,
      );
    }
  }
}
