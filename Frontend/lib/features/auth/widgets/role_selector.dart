import 'package:flutter/material.dart';

class RoleSelector extends StatelessWidget {
  const RoleSelector({required this.value, required this.onChanged, super.key});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
        initialValue: value,
        decoration: const InputDecoration(labelText: 'Role'),
        items: const ['student', 'teacher', 'parent', 'admin']
            .map((role) => DropdownMenuItem(value: role, child: Text(role)))
            .toList(),
        onChanged: (role) {
          if (role != null) onChanged(role);
        },
      );
}