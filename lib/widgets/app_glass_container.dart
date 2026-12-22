import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mybase/core/theme/app_spacing.dart';

/// A frosted "liquid glass" panel: blurs what is behind it, with a soft
/// light edge. Built with Flutter only (no package).
///
/// Use it on top of colorful content (photos, gradients, maps): on a plain
/// background it just looks grey. Keep it for a few places (bars, sheets).
class AppGlassContainer extends StatelessWidget {
  const AppGlassContainer({
    super.key,
    required this.child,
    this.blur = 18,
    this.opacity = 0.16,
    this.radius = AppRadius.xl,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.tint,
  });

  final Widget child;
  final double blur;

  /// How much white (light mode: black) is mixed in. 0.1–0.3 looks best.
  final double opacity;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = tint ?? Colors.white;
    final shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            // Brighter at the top-left, like light on glass.
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                base.withValues(alpha: opacity + 0.08),
                base.withValues(alpha: opacity * 0.5),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: dark ? 0.18 : 0.45),
              width: 1,
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
