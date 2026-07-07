import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/shop_provider.dart';

/// Full-screen subtle background wrapper.
class PageBackground extends StatelessWidget {
  final Widget child;

  const PageBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  shop.activeBackground.gradient.colors.first.withValues(alpha: isDark ? 0.15 : 0.08),
                  isDark ? shop.activeTheme.darkBackground : shop.activeTheme.background,
                ],
                stops: const [0.0, 0.35],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Applies purchased background gradient to screen headers.
class PageBackgroundHeader extends StatelessWidget {
  final Widget child;
  final double height;

  const PageBackgroundHeader({super.key, required this.child, this.height = 200});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: shop.activeBackground.gradient),
            child: Container(color: Colors.white.withValues(alpha: isDark ? 0.04 : 0.25)),
          ),
        ),
        child,
      ],
    );
  }
}
