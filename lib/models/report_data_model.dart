// lib/models/report_data_model.dart

import 'package:flutter/material.dart';

class ReportData {
  final String category;
  final double amount;
  final Color color;
  // Index opsional/nullable
  final int? index;

  ReportData({
    required this.category,
    required this.amount,
    required this.color,
    this.index, 
  });
}


const Map<String, Color> categoryColors = {
  'Food': Colors.deepOrange,
  'Transport': Colors.blue,
  'Salary': Colors.green,
  'Investment': Colors.teal,
  'Entertainment': Colors.purple,
  'Utilities': Colors.cyan,
  'Other': Colors.grey,
};
