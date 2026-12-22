/// Space between and inside things, in logical pixels (dp).
///
/// All values are multiples of 4, so every screen lines up the same way.
/// Use them instead of typing numbers:
///
/// ```dart
/// padding: const EdgeInsets.all(AppSpacing.lg),
/// AppSpacing.md.h,                        // SizedBox(height: 12)
/// context.space(AppSpacing.lg)            // bigger on tablet / web
/// ```
abstract final class AppSpacing {
  /// 4 — tiny: between an icon and its text, a title and its subtitle.
  static const double xs = 4;

  /// 8 — small: between chips, between items in a tight row.
  static const double sm = 8;

  /// 12 — medium: between fields of a form, between list items.
  static const double md = 12;

  /// 16 — large: page side padding on phones, inside cards.
  static const double lg = 16;

  /// 24 — extra large: between sections of a page.
  static const double xl = 24;

  /// 32 — very large: top of a page, around empty-state pictures.
  static const double xxl = 32;
}

/// How round the corners are.
///
/// ```dart
/// borderRadius: BorderRadius.circular(AppRadius.md),
/// ```
abstract final class AppRadius {
  /// 8 — small: chips, tags, small buttons.
  static const double sm = 8;

  /// 12 — medium: text fields, buttons, code boxes.
  static const double md = 12;

  /// 16 — large: cards, images in lists.
  static const double lg = 16;

  /// 24 — extra large: bottom sheets, dialogs, big hero cards.
  static const double xl = 24;

  /// 999 — pill: fully round ends (badges, pill buttons).
  static const double pill = 999;
}
