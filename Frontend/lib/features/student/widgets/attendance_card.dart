import 'package:flutter/material.dart';

class AttendanceCard extends StatelessWidget {
  const AttendanceCard({required this.percentage, super.key});

  final double percentage;

  @override
  Widget build(BuildContext context) => Card(child: ListTile(title: const Text('Attendance'), trailing: Text('${percentage.toStringAsFixed(0)}%')));
}