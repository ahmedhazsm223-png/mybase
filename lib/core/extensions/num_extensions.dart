import 'package:flutter/widgets.dart';

extension NumGapX on num {
  /// Vertical space: `16.h` = SizedBox(height: 16).
  SizedBox get h => SizedBox(height: toDouble());

  /// Horizontal space: `8.w` = SizedBox(width: 8).
  SizedBox get w => SizedBox(width: toDouble());

  Duration get ms => Duration(milliseconds: round());
  Duration get seconds => Duration(milliseconds: (this * 1000).round());
}
