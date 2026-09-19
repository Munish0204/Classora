import 'package:flutter/material.dart';

class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  final subjectController = TextEditingController();
  final descriptionController = TextEditingController();
  String selectedCategory = 'Technical Issue';

  static const categories = [
    'Technical Issue',
    'Login Problem',
    'Homework Problem',
    'Attendance Problem',
    'Exam / Result Problem',
    'Other',
  ];

  @override
  void dispose() {
    subjectController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _submitReport() {
    if (subjectController.text.trim().isEmpty || descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields.')),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Report Submitted'),
        content: const Text('Your problem has been submitted successfully. Our support team will review it.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report a Problem'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text('Tell us about the issue', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Provide some details so our support team can help you.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 22),
          const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(
            initialValue: selectedCategory,
            items: categories.map((category) => DropdownMenuItem(value: category, child: Text(category))).toList(),
            onChanged: (value) => setState(() => selectedCategory = value ?? selectedCategory),
          ),
          const SizedBox(height: 18),
          const Text('Subject', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          TextField(controller: subjectController, decoration: const InputDecoration(hintText: 'Enter problem subject')),
          const SizedBox(height: 18),
          const Text('Description', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          TextField(
            controller: descriptionController,
            maxLines: 6,
            decoration: const InputDecoration(hintText: 'Describe the problem...'),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 52,
            child: FilledButton(onPressed: _submitReport, child: const Text('Submit Report')),
          ),
        ],
      ),
    );
  }
}
