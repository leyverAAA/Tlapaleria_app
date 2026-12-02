import 'package:flutter/foundation.dart';

import '/data/repositories/sale_repository.dart';
import '/features/cart/cart_provider.dart';
import '/models/app_user.dart';
import '/models/sale.dart';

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
  String? _error;

  SalesProvider({SaleRepository? repository, List<Sale>? initialSales})
    : _repository = repository ?? SaleRepository(),
      _sales = List<Sale>.from(initialSales ?? const []);

  List<Sale> get sales => List.unmodifiable(_sales);
  bool get isLoading => _isLoading;
  bool get lastSalePersisted => _lastSalePersisted;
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

  Future<Sale> recordSale({
    required List<CartItem> items,
    required double total,
    AppUser? seller,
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

    Sale saved;
    _lastSalePersisted = true;
    try {
      saved = await _repository.registrarVenta(draft);
    } catch (e) {
      _lastSalePersisted = false;
      debugPrint('Guardando venta localmente tras error de red: $e');
      saved = Sale(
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

    _sales = [saved, ..._sales];
    notifyListeners();
    return saved;
  }
}
