import 'package:flutter/material.dart';
import 'package:mybase/core/theme/app_spacing.dart';

enum AppButtonKind { primary, secondary, text, danger }

/// The app's button: one look everywhere, with a loading state.
///
/// ```dart
/// AppButton('Save', onPressed: save, loading: state.isLoading)
/// AppButton.secondary('Cancel', onPressed: () => context.pop())
/// ```
class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : kind = AppButtonKind.primary;
  const AppButton.secondary(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : kind = AppButtonKind.secondary;
  const AppButton.text(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
  }) : kind = AppButtonKind.text;
  const AppButton.danger(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  }) : kind = AppButtonKind.danger;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final AppButtonKind kind;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    const size = Size(64, 48);
    final child =
        loading
            ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
            : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(label),
              ],
            );
    final press = loading ? null : onPressed;
    final button = switch (kind) {
      AppButtonKind.primary => FilledButton(
        onPressed: press,
        style: FilledButton.styleFrom(minimumSize: size, shape: shape),
        child: child,
      ),
      AppButtonKind.danger => FilledButton(
        onPressed: press,
        style: FilledButton.styleFrom(
          minimumSize: size,
          shape: shape,
          backgroundColor: c.error,
          foregroundColor: c.onError,
        ),
        child: child,
      ),
      AppButtonKind.secondary => OutlinedButton(
        onPressed: press,
        style: OutlinedButton.styleFrom(minimumSize: size, shape: shape),
        child: child,
      ),
      AppButtonKind.text => TextButton(
        onPressed: press,
        style: TextButton.styleFrom(minimumSize: size, shape: shape),
        child: child,
      ),
    };
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
