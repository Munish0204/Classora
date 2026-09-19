import 'package:flutter/material.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  static const messages = [
    ('Class Teacher', 'Please bring your science project tomorrow.', '10:30 AM', true),
    ('Mathematics Teacher', 'Mathematics homework has been updated.', 'Yesterday', true),
    ('School Administration', 'Parent-Teacher meeting scheduled for 18 Sep.', '17 Sep', false),
    ('Class Teacher', 'Tomorrow will be a regular school day.', '16 Sep', false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: messages.length,
        itemBuilder: (context, index) => _messageCard(context, messages[index]),
      ),
    );
  }

  Widget _messageCard(BuildContext context, (String, String, String, bool) message) {
    final colorScheme = Theme.of(context).colorScheme;
    final (name, text, time, unread) = message;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openMessage(context, message),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: colorScheme.primaryContainer,
                child: Text(
                  name[0],
                  style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(name, style: TextStyle(fontWeight: unread ? FontWeight.w700 : FontWeight.w600)),
                        ),
                        Text(time, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              if (unread) ...[
                const SizedBox(width: 8),
                Container(width: 8, height: 8, decoration: BoxDecoration(color: colorScheme.primary, shape: BoxShape.circle)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _openMessage(BuildContext context, (String, String, String, bool) message) {
    final (name, text, time, _) = message;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(time, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 18),
            Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
