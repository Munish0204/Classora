import 'package:flutter/material.dart';

class EmptyWidget extends StatelessWidget {
  const EmptyWidget({this.message = 'Nothing here yet', super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(child: Text(message));
}