import 'package:flutter/material.dart';

class ResultCard extends StatelessWidget {
  const ResultCard({required this.exam, required this.percentage, super.key});

  final String exam;
  final double percentage;

  @override
  Widget build(BuildContext context) => Card(child: ListTile(title: Text(exam), trailing: Text('${percentage.toStringAsFixed(1)}%')));
}