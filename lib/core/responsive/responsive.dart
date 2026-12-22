import 'package:flutter/widgets.dart';

/// Screen sizes, by width (Material 3 window size classes).
enum DeviceType { phone, tablet, desktop }

abstract final class Breakpoints {
  static const tablet = 600.0;
  static const desktop = 1024.0;

  /// Content stops growing at this width on big screens (web).
  static const maxContentWidth = 1200.0;
}

extension ResponsiveX on BuildContext {
  DeviceType get deviceType {
    final w = MediaQuery.sizeOf(this).width;
    if (w >= Breakpoints.desktop) return DeviceType.desktop;
    if (w >= Breakpoints.tablet) return DeviceType.tablet;
    return DeviceType.phone;
  }

  bool get isPhone => deviceType == DeviceType.phone;
  bool get isTablet => deviceType == DeviceType.tablet;
  bool get isDesktop => deviceType == DeviceType.desktop;

  /// Picks a value per screen size; tablet/desktop fall back to the smaller.
  ///
  /// `context.responsive(phone: 2, tablet: 3, desktop: 5)` → grid columns.
  T responsive<T>({required T phone, T? tablet, T? desktop}) =>
      switch (deviceType) {
        DeviceType.phone => phone,
        DeviceType.tablet => tablet ?? phone,
        DeviceType.desktop => desktop ?? tablet ?? phone,
      };

  /// Space that grows on bigger screens: ×1 phone, ×1.25 tablet, ×1.5 desktop.
  double space(double phone) =>
      responsive(phone: phone, tablet: phone * 1.25, desktop: phone * 1.5);

  /// Side padding of a page: 16 phone, 32 tablet, 48 desktop.
  double get pagePadding =>
      responsive(phone: 16.0, tablet: 32.0, desktop: 48.0);

  /// Grid columns that fit items about [itemWidth] wide.
  int columns({double itemWidth = 180, int min = 1, int max = 6}) =>
      (MediaQuery.sizeOf(this).width / itemWidth).floor().clamp(min, max);
}

/// Builds a different layout per screen size.
///
/// ```dart
/// ResponsiveLayout(
///   phone: (_) => const OrdersList(),
///   tablet: (_) => const Row(children: [OrdersList(), OrderDetails()]),
/// )
/// ```
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.phone,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder phone;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) => context.responsive(
    phone: phone,
    tablet: tablet,
    desktop: desktop,
  )(context);
}

/// Centers the page and stops it growing too wide on web / big tablets,
/// with side padding that fits the screen.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
        child: child,
      ),
    ),
  );
}

/// A grid whose columns follow the screen width.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.itemWidth = 180,
    this.spacing = 12,
    this.aspectRatio = 1,
  });

  final List<Widget> children;
  final double itemWidth;
  final double spacing;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) => GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: context.columns(itemWidth: itemWidth),
    mainAxisSpacing: spacing,
    crossAxisSpacing: spacing,
    childAspectRatio: aspectRatio,
    children: children,
  );
}
