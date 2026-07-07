import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/customers_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/customer_card.dart';
import '../../widgets/page_background.dart';
import '../main_shell.dart';
import '../shop/shop_screen.dart';
import 'customer_form_sheet.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  static CustomersScreenState? of(BuildContext context) =>
      context.findAncestorStateOfType<CustomersScreenState>();

  @override
  State<CustomersScreen> createState() => CustomersScreenState();
}

class CustomersScreenState extends State<CustomersScreen> {
  final _searchCtrl = TextEditingController();

  void setFilter(String filter) {
    context.read<CustomersProvider>().setFilter(filter);
    setState(() {});
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customers = context.watch<CustomersProvider>();
    final shop = context.watch<ShopProvider>();
    final list = customers.filteredCustomers;
    final limit = customers.customerLimit(shop);
    final canAdd = customers.canAddCustomer(shop);
    final filters = shop.hasAdvancedFilters
        ? const ['all', 'overdue', 'today', 'upcoming', 'no_schedule']
        : const ['all'];

    return PageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _onAdd(context, canAdd, limit),
          icon: const Icon(Icons.person_add_rounded),
          label: Text(AppStrings.t(context, 'addCustomer')),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.t(context, 'customersTitle'),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      ),
                    ),
                    const CoinBalanceChip(),
                  ],
                ),
              ),
              if (limit > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${customers.totalCount}/$limit',
                      style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: customers.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: AppStrings.t(context, 'search'),
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              customers.setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              if (filters.length > 1)
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    children: filters.map((f) {
                      final active = customers.filter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_filterLabel(context, f)),
                          selected: active,
                          onSelected: (_) => customers.setFilter(f),
                          showCheckmark: false,
                        ),
                      );
                    }).toList(),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: _LockedFiltersBanner(),
                ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Text(
                          AppStrings.t(context, 'noResults'),
                          style: const TextStyle(color: AppColors.onSurfaceVariant),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => CustomerCard(
                          customer: list[i],
                          highlight: _highlightFor(list[i], shop),
                          onTap: () => CustomerFormSheet.show(context, customer: list[i]),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _filterLabel(BuildContext context, String filter) => switch (filter) {
        'overdue' => AppStrings.t(context, 'filterOverdue'),
        'today' => AppStrings.t(context, 'filterToday'),
        'upcoming' => AppStrings.t(context, 'filterUpcoming'),
        'no_schedule' => AppStrings.t(context, 'filterNoSchedule'),
        _ => AppStrings.t(context, 'filterAll'),
      };

  CustomerHighlight? _highlightFor(customer, ShopProvider shop) {
    if (!shop.hasCallReminder) return null;
    if (customer.isOverdue) return CustomerHighlight.overdue;
    if (customer.isDueToday) return CustomerHighlight.today;
    return null;
  }

  void _onAdd(BuildContext context, bool canAdd, int limit) {
    if (!canAdd) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.t(context, 'customerLimitReached', {'limit': limit.toString()})),
          action: SnackBarAction(
            label: AppStrings.t(context, 'navShop'),
            onPressed: () => MainShell.of(context)?.openShop(tab: ShopRewardsTab.features),
          ),
        ),
      );
      return;
    }
    CustomerFormSheet.show(context);
  }
}

class _LockedFiltersBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => MainShell.of(context)?.openShop(tab: ShopRewardsTab.features),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.lock_outline, size: 16, color: AppColors.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppStrings.t(context, 'advancedFiltersLocked'),
                  style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                ),
              ),
              const Icon(Icons.chevron_right, size: 16, color: AppColors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
