import 'package:flutter/material.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  static const faqs = [
    ('How can I view my attendance?', 'Open the Attendance section from the student dashboard to view your attendance percentage and subject-wise attendance.'),
    ('Where can I find my homework?', 'Open Homework from the bottom navigation bar. You can view pending, completed and all homework.'),
    ('Where can I find study materials?', 'Open Homework and select Study Materials to access notes, question papers and reference materials.'),
    ('How can I view my exam results?', 'Open Exams from the bottom navigation and select the Results section.'),
    ('How can I change my password?', 'Go to More > Settings > Change Password and enter your current and new password.'),
    ('How can I change the application language?', 'Go to More > Settings > Language and select your preferred language.'),
    ('Who provides announcements?', 'Announcements are published by authorized school administrators or teachers through the Classora system.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Frequently Asked Questions'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: faqs.length,
        itemBuilder: (context, index) => Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ExpansionTile(
            title: Text(faqs[index].$1, style: const TextStyle(fontWeight: FontWeight.w600)),
            childrenPadding: const EdgeInsets.fromLTRB(15, 0, 15, 16),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(faqs[index].$2, style: Theme.of(context).textTheme.bodySmall),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
