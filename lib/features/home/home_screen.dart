import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '/core/theme/app_theme.dart';
import '/core/utils/formato.dart';
import '/core/widgets/brand_header.dart';
import '/core/widgets/cart_action_button.dart';
import '/core/widgets/custom_button.dart';
import '/core/widgets/section_header.dart';
import '/features/auth/auth_provider.dart';
import '/features/cart/cart_provider.dart';
import '/features/sales/sales_provider.dart';
import '/features/shell/navigation_controller.dart';
import '/models/app_user.dart';
import '/models/sale.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _startNewSale(BuildContext context, CartProvider cart) async {
    final navigation = context.read<NavigationController>();
    if (cart.items.isEmpty) {
      navigation.goToCatalog();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Iniciar nueva venta?'),
        content: Text(
          'Se vaciará la venta actual con ${cart.itemCount} '
          'artículo${cart.itemCount == 1 ? '' : 's'} por '
          '${formatoPrecio(cart.total)}. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sí, vaciar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    cart.clear();
    navigation.goToCatalog();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final sales = context.watch<SalesProvider>();
    final auth = context.watch<AuthProvider>();
    final navigation = context.read<NavigationController>();
    final user = auth.currentUser;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightStatusIcons,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            BrandHeader(
              eyebrow: user == null
                  ? 'Bienvenido'
                  : '${user.role.label} · ${user.name}',
              title: 'Punto de venta',
              trailing: const CartActionButton(
                icon: Icons.point_of_sale,
                color: Colors.white,
                badgeColor: Colors.white,
                badgeTextColor: AppColors.primaryOrange,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    user == null
                        ? 'Tu tlapalería en la palma de tu mano'
                        : '${user.role.label}: ${user.name}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 13.5,
                      height: 1.4,
                      color: Color(0xE6FFFFFF),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _QuickActions(
                    onExplore: navigation.goToCatalog,
                    onSearch: navigation.goToCatalog,
                    onSale: navigation.goToCart,
                    onCheckout: navigation.goToCart,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Tu venta'),
                  const SizedBox(height: 10),
                  if (cart.items.isEmpty)
                    _StartSaleCard(onStart: () => _startNewSale(context, cart))
                  else
                    _CurrentSaleCard(
                      itemCount: cart.itemCount,
                      total: cart.total,
                      onContinue: navigation.goToCart,
                      onNewSale: () => _startNewSale(context, cart),
                    ),
                  const SizedBox(height: 22),
                  _DailySalesHistorySection(salesProvider: sales),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback onExplore;
  final VoidCallback onSearch;
  final VoidCallback onSale;
  final VoidCallback onCheckout;

  const _QuickActions({
    required this.onExplore,
    required this.onSearch,
    required this.onSale,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.floating,
      ),
      child: Row(
        children: [
          _QuickAction(
            icon: Icons.storefront_outlined,
            label: 'Explorar',
            onTap: onExplore,
          ),
          _QuickAction(
            icon: Icons.search_rounded,
            label: 'Buscar',
            onTap: onSearch,
          ),
          _QuickAction(
            icon: Icons.receipt_long_outlined,
            label: 'Mi venta',
            onTap: onSale,
          ),
          _QuickAction(
            icon: Icons.credit_card_outlined,
            label: 'Cobrar',
            onTap: onCheckout,
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.orangeTint,
                ),
                child: Icon(icon, size: 21, color: AppColors.primaryOrange),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppTheme.bodyFont,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartSaleCard extends StatelessWidget {
  final VoidCallback onStart;

  const _StartSaleCard({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return _SaleCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _SaleIcon(icon: Icons.point_of_sale_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No hay venta en curso',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Empieza una venta nueva y agrega productos del catálogo.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              label: 'Nueva venta',
              icon: Icons.add_shopping_cart_rounded,
              onPressed: onStart,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentSaleCard extends StatelessWidget {
  final int itemCount;
  final double total;
  final VoidCallback onContinue;
  final VoidCallback onNewSale;

  const _CurrentSaleCard({
    required this.itemCount,
    required this.total,
    required this.onContinue,
    required this.onNewSale,
  });

  @override
  Widget build(BuildContext context) {
    return _SaleCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _SaleIcon(icon: Icons.receipt_long_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Venta en curso',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$itemCount artículo${itemCount == 1 ? '' : 's'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'TOTAL ACTUAL',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.1,
              color: AppColors.inkMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatoPrecio(total),
            style: const TextStyle(
              fontFamily: AppTheme.displayFont,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: AppColors.primaryOrange,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              label: 'Continuar venta',
              icon: Icons.arrow_forward_rounded,
              onPressed: onContinue,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: onNewSale,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Nueva venta'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaleCardShell extends StatelessWidget {
  final Widget child;

  const _SaleCardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );
  }
}

class _SaleIcon extends StatelessWidget {
  final IconData icon;

  const _SaleIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.orangeTint,
      ),
      child: Icon(icon, size: 24, color: AppColors.primaryOrange),
    );
  }
}

class _DailySalesHistorySection extends StatelessWidget {
  final SalesProvider salesProvider;

  const _DailySalesHistorySection({required this.salesProvider});

  void _showSaleDetail(BuildContext context, Sale sale) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Ticket · ${formatoHora(sale.createdAt)}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${formatoDiaEtiqueta(sale.createdAt)}'
                '${sale.sellerName.isNotEmpty ? ' · ${sale.sellerName}' : ''}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              for (final item in sale.items) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.quantity}x ${item.productName}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatoPrecio(item.subtotal),
                        style: const TextStyle(
                          fontFamily: AppTheme.bodyFont,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Total cobrado',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const Spacer(),
                  Text(
                    formatoPrecio(sale.total),
                    style: const TextStyle(
                      fontFamily: AppTheme.displayFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summaries = salesProvider.dailySummaries;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Historial de ventas por día'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _HistoryStatTile(
                icon: Icons.today_rounded,
                label: 'Ventas de hoy',
                value: '${salesProvider.todayCount}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _HistoryStatTile(
                icon: Icons.payments_outlined,
                label: 'Total del día',
                value: formatoPrecio(salesProvider.todayTotal),
                highlight: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (salesProvider.isLoading && summaries.isEmpty)
          const _SaleCardShell(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (summaries.isEmpty)
          _SaleCardShell(
            child: Row(
              children: [
                const _SaleIcon(icon: Icons.history_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Aún no hay ventas registradas',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Al cobrar una venta se guardará aquí organizada por día.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < summaries.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _DaySummaryCard(
              summary: summaries[i],
              onTapSale: (sale) => _showSaleDetail(context, sale),
            ),
          ],
      ],
    );
  }
}

class _HistoryStatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  const _HistoryStatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.orangeTint,
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryOrange),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.displayFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: highlight ? AppColors.primaryOrange : AppColors.ink,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySummaryCard extends StatelessWidget {
  final DailySalesSummary summary;
  final ValueChanged<Sale> onTapSale;

  const _DaySummaryCard({required this.summary, required this.onTapSale});

  @override
  Widget build(BuildContext context) {
    return _SaleCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatoDiaEtiqueta(summary.date),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${summary.totalTickets} venta${summary.totalTickets == 1 ? '' : 's'} · '
                      '${summary.totalItems} artículo${summary.totalItems == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatoPrecio(summary.totalAmount),
                style: const TextStyle(
                  fontFamily: AppTheme.displayFont,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryOrange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          for (var i = 0; i < summary.sales.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            InkWell(
              onTap: () => onTapSale(summary.sales[i]),
              borderRadius: AppRadius.smAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.orangeTint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        formatoHora(summary.sales[i].createdAt),
                        style: const TextStyle(
                          fontFamily: AppTheme.bodyFont,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.orangeDeep,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary.sales[i].items.isEmpty
                                ? 'Venta de mostrador'
                                : summary.sales[i].items
                                      .map(
                                        (item) =>
                                            '${item.quantity}x ${item.productName}',
                                      )
                                      .join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${summary.sales[i].itemCount} art.'
                            '${summary.sales[i].sellerName.isNotEmpty ? ' · ${summary.sales[i].sellerName}' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatoPrecio(summary.sales[i].total),
                      style: const TextStyle(
                        fontFamily: AppTheme.displayFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.inkMuted,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
