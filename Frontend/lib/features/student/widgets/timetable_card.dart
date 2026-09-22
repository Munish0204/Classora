import 'package:flutter/material.dart';

class TimetableCard extends StatelessWidget {
  const TimetableCard({required this.subject, required this.time, super.key});

  final String subject;
  final String time;

  @override
  Widget build(BuildContext context) => ListTile(title: Text(subject), subtitle: Text(time));
}