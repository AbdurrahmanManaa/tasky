import 'dart:ui';

class LegendItemModel {
  final Color indicatorColor;
  final String label;
  final int count;
  final Color labelColor;
  final Color countColor;

  LegendItemModel({
    required this.indicatorColor,
    required this.label,
    required this.count,
    required this.labelColor,
    required this.countColor,
  });
}
