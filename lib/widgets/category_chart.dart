import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';

class CategoryChart extends StatelessWidget {
  final List<Category> categories;
  final int totalAmount;

  const CategoryChart({
    super.key,
    required this.categories,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,###');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '카테고리별 지출 비율',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: context.primaryText,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sections: categories
                          .map(
                            (c) => PieChartSectionData(
                              color: c.color,
                              value: c.percentage,
                              radius: 40,
                              showTitle: false,
                            ),
                          )
                          .toList(),
                      centerSpaceRadius: 48,
                      sectionsSpace: 2,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₩${formatter.format(totalAmount)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: context.primaryText,
                        ),
                      ),
                      Text(
                        '총 지출',
                        style: TextStyle(
                          fontSize: 11,
                          color: context.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: categories
                    .map((c) => _LegendItem(category: c))
                    .toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Category category;

  const _LegendItem({required this.category});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: category.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              category.name,
              style: TextStyle(
                fontSize: 13,
                color: context.primaryText,
              ),
            ),
          ),
          Text(
            '${category.percentage.toInt()}%',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
