import 'package:flutter/material.dart';
import 'package:tasky/features/tasks/data/models/legend_item_model.dart';

class LegendItem extends StatelessWidget {
  const LegendItem({super.key, required this.legendItemModel});
  final LegendItemModel legendItemModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: legendItemModel.indicatorColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            legendItemModel.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: legendItemModel.labelColor,
            ),
          ),
          const Spacer(),
          Text(
            '${legendItemModel.count}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: legendItemModel.countColor,
            ),
          ),
        ],
      ),
    );
  }
}
