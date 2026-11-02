import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/furniflow_semantic_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/sales_order.dart';
import '../../providers/factory_dashboard_provider.dart';
import '../../providers/pulse_alerts_provider.dart';
import '../../widgets/furniflow_drawer.dart';
import '../../widgets/status_badge.dart';
import '../ai_assistant/ai_chat_assistant_screen.dart';
import '../ai_assistant/ai_insights_screen.dart';
import '../inventory/inventory_screen.dart';
import '../manufacturing/manufacturing_orders_screen.dart';
import '../orders/create_order_screen.dart';
import '../orders/order_detail_screen.dart';
import '../orders/orders_list_screen.dart';
import '../purchasing/purchasing_screen.dart';

/// Width at which the navigation shell swaps the floating bottom bar for a rail.
const double _shellTabletBreakpoint = 640;

/// Space reserved under the content so the floating bottom bar never covers it.
const double _bottomNavClearance = 96;

class FactoryDashboardScreen extends StatefulWidget {
  const FactoryDashboardScreen({super.key});

  @override
  State<FactoryDashboardScreen> createState() => _FactoryDashboardScreenState();
}

class _FactoryDashboardScreenState extends State<FactoryDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FactoryDashboardProvider>().loadDashboardData();
      final alertsProvider = Provider.of<PulseAlertsProvider?>(context, listen: false);
      alertsProvider?.loadAlerts();
    });
  }

  void _push(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _openCreateOrder() async {
    final result = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CreateOrderScreen()));
    if (result == true && mounted) {
      context.read<FactoryDashboardProvider>().loadDashboardData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<FactoryDashboardProvider>();
    final loc = AppLocalizations.of(context);
    final isArabic = loc.locale.languageCode == 'ar';
    final media = MediaQuery.of(context);
    final hasBottomBar = media.size.width < _shellTabletBreakpoint;

    // Two KPI columns only when each column keeps ~130 logical px of
    // *unscaled* width; large text-scale settings fall back to one column.
    final textScale = media.textScaler.scale(1);
    final isCompact = (media.size.width - 32) / textScale < 260;

    final showError = !dashboard.isLoading && dashboard.errorMessage != null;

    return Scaffold(
      drawer: const FurniFlowDrawer(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => dashboard.loadDashboardData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              hasBottomBar ? _bottomNavClearance : 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _DashboardHeader(),
                const SizedBox(height: 16),
                if (showError)
                  _ErrorState(
                    loc: loc,
                    onRetry: () => dashboard.loadDashboardData(),
                  )
                else ...[
                  if (!dashboard.isLoading &&
                      dashboard.delayedOrdersCount > 0) ...[
                    _AttentionBanner(
                      message: loc
                          .text('delayed_orders_alert')
                          .replaceAll(
                            '{count}',
                            dashboard.delayedOrdersCount.toString(),
                          ),
                      actionLabel: loc.text('review_orders'),
                      onTap: () => _push(const OrdersListScreen()),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _KpiGrid(
                    isCompact: isCompact,
                    tiles: [
                      _KpiTile(
                        icon: Icons.schedule_rounded,
                        label: loc.text('delayed_orders'),
                        value: dashboard.delayedOrdersCount,
                        isLoading: dashboard.isLoading,
                        isAlert: dashboard.delayedOrdersCount > 0,
                        onTap: () => _push(const OrdersListScreen()),
                      ),
                      _KpiTile(
                        icon: Icons.precision_manufacturing_rounded,
                        label: loc.text('in_production'),
                        value: dashboard.inProductionCount,
                        isLoading: dashboard.isLoading,
                        onTap: () => _push(const ManufacturingOrdersScreen()),
                      ),
                      _KpiTile(
                        icon: Icons.inventory_2_rounded,
                        label: loc.text('low_stock_materials'),
                        value: dashboard.lowStockMaterialsCount,
                        isLoading: dashboard.isLoading,
                        isAlert: dashboard.lowStockMaterialsCount > 0,
                        onTap: () => _push(const InventoryScreen()),
                      ),
                      _KpiTile(
                        icon: Icons.receipt_long_rounded,
                        label: loc.text('total_orders'),
                        value: dashboard.totalOrdersCount,
                        isLoading: dashboard.isLoading,
                        onTap: () => _push(const OrdersListScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // The single filled (primary) action on this screen.
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: _openCreateOrder,
                    child: Text(loc.text('create_new_order')),
                  ),
                  const SizedBox(height: 24),
                  _PipelineCard(
                    dashboard: dashboard,
                    loc: loc,
                    isCompact: isCompact,
                  ),
                  Builder(
                    builder: (context) {
                      final pulse = Provider.of<PulseAlertsProvider?>(context);
                      if (pulse == null || pulse.openShortageCount == 0) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: _ShortagePulseBanner(
                          count: pulse.openShortageCount,
                          isArabic: isArabic,
                          onTap: () => _push(const PurchasingScreen()),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _MaterialSavingsBanner(
                    loc: loc,
                    onTap: () => _push(const AiInsightsScreen()),
                  ),
                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: loc.text('recent_orders'),
                    actionLabel: loc.text('view_all'),
                    onAction: () => _push(const OrdersListScreen()),
                  ),
                  const SizedBox(height: 8),
                  if (dashboard.isLoading)
                    const _OrdersSkeleton()
                  else if (dashboard.recentOrders.isEmpty)
                    _EmptyOrdersState(loc: loc, onCreate: _openCreateOrder)
                  else
                    for (final order in dashboard.recentOrders) ...[
                      _OrderListItem(
                        order: order,
                        loc: loc,
                        onTap: () =>
                            _push(OrderDetailScreen(orderId: order.id)),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Header
// -----------------------------------------------------------------------------
class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final themeProvider = context.read<ThemeProvider>();
    final localeProvider = context.read<LocaleProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Row(
      children: [
        // Builder gives a context below this screen's Scaffold, so the
        // dashboard's own drawer opens (not the navigation shell's Scaffold).
        Builder(
          builder: (scaffoldContext) => IconButton(
            tooltip: loc.text('open_menu'),
            style: IconButton.styleFrom(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
            ),
            icon: const Icon(Icons.weekend_rounded),
            onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                loc.text('app_title'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.overline(context),
              ),
              Text(
                loc.text('factory_dashboard'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: loc.text('ai_business_assistant'),
          color: scheme.primary,
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AiChatAssistantScreen()),
          ),
        ),
        PopupMenuButton<String>(
          tooltip: loc.text('more_options'),
          icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
          onSelected: (val) {
            if (val == 'theme') themeProvider.toggleTheme();
            if (val == 'locale') localeProvider.toggleLocale();
          },
          itemBuilder: (ctx) => [
            PopupMenuItem(
              value: 'locale',
              child: Text(loc.text('switch_language')),
            ),
            PopupMenuItem(
              value: 'theme',
              child: Text(loc.text(isDark ? 'light_mode' : 'dark_mode')),
            ),
          ],
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// KPI tiles
// -----------------------------------------------------------------------------
class _KpiGrid extends StatelessWidget {
  final bool isCompact;
  final List<_KpiTile> tiles;

  const _KpiGrid({required this.isCompact, required this.tiles});

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            tiles[i],
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 12));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < tiles.length
                    ? tiles[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

class _KpiTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final bool isLoading;
  final bool isAlert;
  final VoidCallback onTap;

  const _KpiTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.isLoading,
    required this.onTap,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = FurniFlowSemanticColors.of(context);
    final accent = isAlert ? semantic.warning : scheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        side: BorderSide(
          color: isAlert ? semantic.warning : scheme.outlineVariant,
          width: AppDimensions.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          button: true,
          label: isLoading ? label : '$label: $value',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (isLoading)
                  const _SkeletonBox(width: 56, height: 30)
                else
                  Text(
                    value.toString(),
                    style: AppTypography.kpiValue(context).copyWith(
                      color: isAlert ? semantic.warning : scheme.onSurface,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Production pipeline
// -----------------------------------------------------------------------------
class _PipelineCard extends StatelessWidget {
  final FactoryDashboardProvider dashboard;
  final AppLocalizations loc;
  final bool isCompact;

  const _PipelineCard({
    required this.dashboard,
    required this.loc,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = FurniFlowSemanticColors.of(context);
    final metrics = [
      (
        loc.text('ready_delivery'),
        dashboard.readyOrdersCount,
        semantic.success,
      ),
      (
        loc.text('completed_orders'),
        dashboard.deliveredOrdersCount,
        semantic.delivered,
      ),
      (
        loc.text('active_work_orders'),
        dashboard.activeWorkOrdersCount,
        semantic.info,
      ),
    ];

    Widget valueText(int value, Color color) => dashboard.isLoading
        ? const _SkeletonBox(width: 32, height: 24)
        : Text(
            value.toString(),
            style: theme.textTheme.titleLarge!.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );

    final Widget body;
    if (isCompact) {
      body = Column(
        children: [
          for (final (label, value, color) in metrics)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(label, style: theme.textTheme.bodyMedium),
                  ),
                  const SizedBox(width: 12),
                  valueText(value, color),
                ],
              ),
            ),
        ],
      );
    } else {
      body = IntrinsicHeight(
        child: Row(
          children: [
            for (var i = 0; i < metrics.length; i++) ...[
              if (i > 0) const VerticalDivider(width: 1),
              Expanded(
                child: Column(
                  children: [
                    valueText(metrics[i].$2, metrics[i].$3),
                    const SizedBox(height: 4),
                    Text(
                      metrics[i].$1,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall!.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.text('production_pipeline'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            body,
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Banners
// -----------------------------------------------------------------------------
class _AttentionBanner extends StatelessWidget {
  final String message;
  final String actionLabel;
  final VoidCallback onTap;

  const _AttentionBanner({
    required this.message,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = FurniFlowSemanticColors.of(context);

    return Material(
      color: semantic.warningContainer,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: semantic.warning),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message,
                      style: theme.textTheme.titleSmall!.copyWith(
                        color: semantic.warning,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      actionLabel,
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: semantic.warning,
                        decoration: TextDecoration.underline,
                        decorationColor: semantic.warning,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: semantic.warning),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShortagePulseBanner extends StatelessWidget {
  final int count;
  final bool isArabic;
  final VoidCallback onTap;

  const _ShortagePulseBanner({
    required this.count,
    required this.isArabic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = FurniFlowSemanticColors.of(context);

    return Material(
      color: semantic.errorContainer,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.notification_important_rounded, color: semantic.error),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic
                          ? 'تنبيه نبض المصنع: يوجد عجز في خامات $count طلبات مؤكدة'
                          : 'Factory Pulse: $count confirmed orders have material shortages',
                      style: theme.textTheme.titleSmall!.copyWith(
                        color: semantic.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isArabic ? 'إصدار طلب شراء فوري لتغطية العجز' : 'Create purchase request now',
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: semantic.error,
                        decoration: TextDecoration.underline,
                        decorationColor: semantic.error,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: semantic.error),
            ],
          ),
        ),
      ),
    );
  }
}

/// Neutral entry point to AI insights. Deliberately shows no savings figure:
/// insight amounts are not yet computed from live production data.
class _MaterialSavingsBanner extends StatelessWidget {
  final AppLocalizations loc;
  final VoidCallback onTap;

  const _MaterialSavingsBanner({required this.loc, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.text('explore_material_savings'),
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loc.text('explore_material_savings_hint'),
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Recent orders
// -----------------------------------------------------------------------------
class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _OrderListItem extends StatelessWidget {
  final SalesOrder order;
  final AppLocalizations loc;
  final VoidCallback onTap;

  const _OrderListItem({
    required this.order,
    required this.loc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isArabic = loc.isArabic;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wrap lets the badge drop below the number at large text sizes.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                    order.orderNumber,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall!.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  StatusBadge(status: order.status, isArabic: isArabic),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                order.customer?.name ?? loc.text('customer'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    Formatters.currency(order.totalAmount, isArabic: isArabic),
                    style: theme.textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    "${loc.text('due_date')}: ${Formatters.date(order.promisedDeliveryDate, isArabic: isArabic)}",
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// States
// -----------------------------------------------------------------------------
class _ErrorState extends StatelessWidget {
  final AppLocalizations loc;
  final VoidCallback onRetry;

  const _ErrorState({required this.loc, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.errorContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cloud_off_rounded, color: scheme.onErrorContainer),
            const SizedBox(height: 12),
            Text(
              loc.text('dashboard_error_title'),
              style: theme.textTheme.titleMedium!.copyWith(
                color: scheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              loc.text('dashboard_error_hint'),
              style: theme.textTheme.bodyMedium!.copyWith(
                color: scheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(loc.text('retry')),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyOrdersState extends StatelessWidget {
  final AppLocalizations loc;
  final VoidCallback onCreate;

  const _EmptyOrdersState({required this.loc, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 32,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              loc.text('no_orders_yet'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              loc.text('no_orders_hint'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: Text(loc.text('create_first_order')),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersSkeleton extends StatelessWidget {
  const _OrdersSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 3; i++) ...[
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBox(width: 120, height: 16),
                  SizedBox(height: 10),
                  _SkeletonBox(width: 180, height: 14),
                  SizedBox(height: 8),
                  _SkeletonBox(width: double.infinity, height: 14),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Static placeholder block. No shimmer: the dashboard is opened many times a
/// day and constant motion adds noise without conveying progress.
class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;

  const _SkeletonBox({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
        ),
      ),
    );
  }
}
