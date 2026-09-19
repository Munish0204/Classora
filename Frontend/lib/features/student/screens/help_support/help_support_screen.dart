import 'package:flutter/material.dart';

import 'faq_screen.dart';
import 'report_problem_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(2, 8, 2, 25),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 12),
            child: Text(
              'How can we help?',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          _supportCard(
            context,
            Icons.chat_bubble_outline_rounded,
            'Frequently Asked Questions',
            'Find answers to common questions',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FAQScreen())),
          ),
          _supportCard(
            context,
            Icons.chat_bubble_outline_rounded,
            'Contact Support',
            'Chat with our support team',
            () => _showContactSupport(context),
          ),
          _supportCard(
            context,
            Icons.mail_outline_rounded,
            'Email Support',
            'Send us an email',
            () => _showEmailSupport(context),
          ),
          _supportCard(
            context,
            Icons.warning_amber_rounded,
            'Report a Problem',
            'Tell us about an issue',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportProblemScreen())),
          ),
        ],
      ),
    );
  }

  Widget _supportCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 18),
          child: Row(
            children: [
              Icon(icon, size: 27, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 5),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }

  void _showContactSupport(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.support_agent_rounded, size: 45),
            const SizedBox(height: 12),
            const Text('Contact Support', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Our support team is available to help you with Classora.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 20),
            _contactOption(
              sheetContext,
              Icons.chat_outlined,
              'Chat with Support',
              'Start a support conversation',
              () {
                Navigator.pop(sheetContext);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Support chat will be available soon.')));
              },
            ),
            const SizedBox(height: 10),
            _contactOption(sheetContext, Icons.phone_outlined, 'Call Support', '+91 98765 43210', () => Navigator.pop(sheetContext)),
          ],
        ),
      ),
    );
  }

  Widget _contactOption(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: Theme.of(context).cardColor,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }

  void _showEmailSupport(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Email Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('For support, send an email to:'),
            SizedBox(height: 10),
            Text('support@classora.com', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close')),
        ],
      ),
    );
  }
}
