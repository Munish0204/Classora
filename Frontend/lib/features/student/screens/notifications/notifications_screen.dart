import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final values = <String, bool>{
    'Push Notifications': true,
    'Homework': true,
    'Exams': true,
    'Announcements': true,
    'Attendance': true,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: values.keys.map((title) {
          return Card(
            child: SwitchListTile(
              title: Text(title),
              subtitle: Text('Receive $title notifications'),
              value: values[title]!,
              onChanged: (value) => setState(() => values[title] = value),
            ),
          );
        }).toList(),
      ),
    );
  }
}
