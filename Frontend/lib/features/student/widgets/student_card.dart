import 'package:flutter/material.dart';

class StudentCard extends StatelessWidget {
  const StudentCard({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context) => ListTile(leading: const Icon(Icons.person), title: Text(name));
}