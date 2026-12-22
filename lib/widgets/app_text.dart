import 'package:flutter/material.dart';

/// The text styles of the app, so every screen uses the same sizes.
enum AppTextStyle { display, title, subtitle, body, label, caption }

/// Text in one of the app's styles.
///
/// ```dart
/// AppText.title('Settings')
/// AppText('Hello', color: context.colors.primary)
/// ```
class AppText extends StatelessWidget {
  const AppText(
    this.text, {
    super.key,
    this.style = AppTextStyle.body,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
  });

  const AppText.display(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
  }) : style = AppTextStyle.display;
  const AppText.title(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
  }) : style = AppTextStyle.title;
  const AppText.subtitle(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
  }) : style = AppTextStyle.subtitle;
  const AppText.label(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
  }) : style = AppTextStyle.label;
  const AppText.caption(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
  }) : style = AppTextStyle.caption;

  final String text;
  final AppTextStyle style;
  final Color? color;
  final FontWeight? weight;
  final TextAlign? align;
  final int? maxLines;

  static TextStyle? resolve(BuildContext context, AppTextStyle style) {
    final t = Theme.of(context).textTheme;
    return switch (style) {
      AppTextStyle.display => t.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      AppTextStyle.title => t.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      AppTextStyle.subtitle => t.titleMedium,
      AppTextStyle.body => t.bodyMedium,
      AppTextStyle.label => t.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      AppTextStyle.caption => t.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    };
  }

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: resolve(context, style)?.copyWith(color: color, fontWeight: weight),
  );
}
