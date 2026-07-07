import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/customer.dart';
import '../../providers/customers_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/customer_card.dart';
import '../../widgets/page_background.dart';
import '../main_shell.dart';
import '../shop/shop_screen.dart';
import '../customers/customer_form_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final customers = context.watch<CustomersProvider>();
    final shop = context.watch<ShopProvider>();
    final today = customers.todayCustomers;
    final overdue = customers.overdueCustomers;
    final upcoming = customers.upcomingCustomers.take(5).toList();
    final showStats = shop.hasStatsPro;

    return PageBackground(
      child: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.t(context, 'homeGreeting'),
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.t(context, 'appName'),
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.t(context, 'homeSubtitle'),
                            style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const CoinBalanceChip(),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _StatsRow(
                  showStats: showStats,
                  todayCount: today.length,
                  overdueCount: overdue.length,
                  upcomingCount: customers.upcomingCustomers.length,
                  totalCount: customers.totalCount,
                ),
              ),
            ),
            if (!showStats)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: _LockedBanner(
                    text: AppStrings.t(context, 'statsProLocked'),
                    onTap: () => MainShell.of(context)?.openShop(tab: ShopRewardsTab.features),
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _SectionHeader(
              title: AppStrings.t(context, 'overdueCalls'),
              count: overdue.length,
              color: AppColors.overdue,
              onViewAll: overdue.isNotEmpty
                  ? () => MainShell.of(context)?.openCustomers(filter: 'overdue')
                  : null,
            )),
            if (overdue.isEmpty)
              SliverToBoxAdapter(child: _EmptySection(message: AppStrings.t(context, 'noOverdue')))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CustomerCard(
                        customer: overdue[i],
                        highlight: shop.hasCallReminder ? CustomerHighlight.overdue : null,
                        onTap: () => CustomerFormSheet.show(context, customer: overdue[i]),
                      ),
                    ),
                    childCount: overdue.length.clamp(0, 3),
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _SectionHeader(
              title: AppStrings.t(context, 'todayCalls'),
              count: today.length,
              color: AppColors.today,
              onViewAll: today.isNotEmpty
                  ? () => MainShell.of(context)?.openCustomers(filter: 'today')
                  : null,
            )),
            if (today.isEmpty)
              SliverToBoxAdapter(child: _EmptySection(message: AppStrings.t(context, 'noCallsToday')))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CustomerCard(
                        customer: today[i],
                        highlight: shop.hasCallReminder ? CustomerHighlight.today : null,
                        onTap: () => CustomerFormSheet.show(context, customer: today[i]),
                      ),
                    ),
                    childCount: today.length,
                  ),
                ),
              ),
            if (upcoming.isNotEmpty) ...[
              SliverToBoxAdapter(child: _SectionHeader(
                title: AppStrings.t(context, 'upcomingCalls'),
                count: customers.upcomingCustomers.length,
                color: AppColors.upcoming,
                onViewAll: () => MainShell.of(context)?.openCustomers(filter: 'upcoming'),
              )),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: CustomerCard(
                        customer: upcoming[i],
                        onTap: () => CustomerFormSheet.show(context, customer: upcoming[i]),
                      ),
                    ),
                    childCount: upcoming.length,
                  ),
                ),
              ),
            ] else
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final bool showStats;
  final int todayCount;
  final int overdueCount;
  final int upcomingCount;
  final int totalCount;

  const _StatsRow({
    required this.showStats,
    required this.todayCount,
    required this.overdueCount,
    required this.upcomingCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final gradient = shop.activeTheme.headerGradient;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: showStats
          ? Row(
              children: [
                _StatCell(value: overdueCount.toString(), label: AppStrings.t(context, 'overdueCalls')),
                _divider(),
                _StatCell(value: todayCount.toString(), label: AppStrings.t(context, 'todayCalls')),
                _divider(),
                _StatCell(value: upcomingCount.toString(), label: AppStrings.t(context, 'upcomingCalls')),
                _divider(),
                _StatCell(value: totalCount.toString(), label: AppStrings.t(context, 'totalCustomers')),
              ],
            )
          : Row(
              children: [
                _StatCell(value: todayCount.toString(), label: AppStrings.t(context, 'todayCalls')),
                _divider(),
                _StatCell(value: totalCount.toString(), label: AppStrings.t(context, 'totalCustomers')),
              ],
            ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 36,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: Colors.white.withValues(alpha: 0.25),
      );
}

class _StatCell extends StatelessWidget {
  final String value;
  final String label;

  const _StatCell({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final VoidCallback? onViewAll;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              count.toString(),
              style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
          const Spacer(),
          if (onViewAll != null)
            TextButton(
              onPressed: onViewAll,
              child: Text(AppStrings.t(context, 'viewAll')),
            ),
        ],
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  final String message;

  const _EmptySection({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _LockedBanner extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _LockedBanner({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warning.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.lock_outline, color: AppColors.warning, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.warning))),
              const Icon(Icons.chevron_right, color: AppColors.warning, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
