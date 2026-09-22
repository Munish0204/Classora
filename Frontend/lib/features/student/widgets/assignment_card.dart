import 'package:flutter/material.dart';

class AssignmentCard extends StatelessWidget {
  const AssignmentCard({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Card(child: ListTile(title: Text(title), leading: const Icon(Icons.assignment_outlined)));
}