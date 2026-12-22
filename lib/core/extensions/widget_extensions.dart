import 'package:flutter/widgets.dart';

extension WidgetX on Widget {
  Widget padAll(double v) => Padding(padding: EdgeInsets.all(v), child: this);
  Widget padH(double v) =>
      Padding(padding: EdgeInsets.symmetric(horizontal: v), child: this);
  Widget padV(double v) =>
      Padding(padding: EdgeInsets.symmetric(vertical: v), child: this);
  Widget center() => Center(child: this);
  Widget expanded([int flex = 1]) => Expanded(flex: flex, child: this);
  Widget onTap(VoidCallback onTap) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: this,
  );
}
