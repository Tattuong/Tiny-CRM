import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../models/customer.dart';
import '../providers/shop_provider.dart';

enum CustomerHighlight { overdue, today }

class CustomerCard extends StatelessWidget {
  final Customer customer;
  final VoidCallback? onTap;
  final CustomerHighlight? highlight;

  const CustomerCard({
    super.key,
    required this.customer,
    this.onTap,
    this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final skin = shop.activeSkin;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat.MMMd();

    Color? borderColor;
    if (highlight == CustomerHighlight.overdue) {
      borderColor = AppColors.overdue;
    } else if (highlight == CustomerHighlight.today) {
      borderColor = AppColors.today;
    }

    Widget card = Material(
      color: isDark ? AppColors.darkSurface : AppColors.surface,
      elevation: skin.elevation,
      borderRadius: BorderRadius.circular(skin.borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(skin.borderRadius),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(skin.borderRadius),
            border: skin.showBorder || borderColor != null
                ? Border.all(
                    color: borderColor ?? (isDark ? Colors.white12 : AppColors.surfaceVariant),
                    width: borderColor != null ? 2 : 1,
                  )
                : null,
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Avatar(name: customer.name, index: customer.name.hashCode),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.name,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (customer.notes.isNotEmpty)
                          Text(
                            customer.notes,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  if (customer.isOverdue)
                    _Badge(text: AppStrings.t(context, 'filterOverdue'), color: AppColors.overdue)
                  else if (customer.isDueToday)
                    _Badge(text: AppStrings.t(context, 'dueToday'), color: AppColors.today),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.history_rounded,
                    label: customer.lastContactAt != null
                        ? dateFmt.format(customer.lastContactAt!)
                        : AppStrings.t(context, 'noLastContact'),
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.phone_forwarded_rounded,
                    label: customer.nextCallAt != null
                        ? dateFmt.format(customer.nextCallAt!)
                        : AppStrings.t(context, 'noNextCall'),
                    accent: customer.isOverdue || customer.isDueToday,
                  ),
                ],
              ),
              if (customer.tags.isNotEmpty && shop.hasCustomTags) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: customer.tags.asMap().entries.map((e) {
                    final color = AppColors.tagPalette[e.key % AppColors.tagPalette.length];
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        e.value,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (skin.blur > 0) {
      card = ClipRRect(
        borderRadius: BorderRadius.circular(skin.borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: skin.blur, sigmaY: skin.blur),
          child: card,
        ),
      );
    }

    return card;
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final int index;

  const _Avatar({required this.name, required this.index});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.tagPalette[index.abs() % AppColors.tagPalette.length];
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Text(initial, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 18)),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool accent;

  const _InfoChip({required this.icon, required this.label, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 14, color: accent ? AppColors.primary : AppColors.onSurfaceVariant),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: accent ? AppColors.primary : AppColors.onSurfaceVariant,
                fontWeight: accent ? FontWeight.w700 : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
