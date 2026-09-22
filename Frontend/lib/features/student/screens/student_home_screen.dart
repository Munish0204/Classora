import 'package:flutter/material.dart';

import '../../../shared/widgets/feature_screen.dart';

class StudentHomeScreen extends StatelessWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const FeatureScreen(
        title: 'Student dashboard',
        description: 'Your attendance, assignments, results, and fees appear here.',
      );
}