import 'package:flutter/material.dart';

class Category {
  final String name;
  final Color color;
  final double percentage;
  final int amount;

  const Category({
    required this.name,
    required this.color,
    required this.percentage,
    required this.amount,
  });
}

class Transaction {
  final String title;
  final String category;
  final int amount;
  final String iconAsset;
  final DateTime date;

  const Transaction({
    required this.title,
    required this.category,
    required this.amount,
    required this.iconAsset,
    required this.date,
  });
}
