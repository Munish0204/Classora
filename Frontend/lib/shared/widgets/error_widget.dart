import 'package:flutter/material.dart';

class ErrorWidgetView extends StatelessWidget {
  const ErrorWidgetView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(child: Text(message));
}