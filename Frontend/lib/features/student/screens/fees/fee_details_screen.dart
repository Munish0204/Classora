import 'package:flutter/material.dart';

class FeeDetailsScreen extends StatelessWidget {
  const FeeDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fee Details'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Outstanding Balance', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  const Text('₹12,500', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  const Text('Due by 30 September 2026', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Online payment will be available soon.'))),
                    child: const Text('Pay Now'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Fee Breakdown', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          _feeRow(context, 'Tuition Fee', '₹10,000'),
          _feeRow(context, 'Transport Fee', '₹1,500'),
          _feeRow(context, 'Activity Fee', '₹1,000'),
          const SizedBox(height: 20),
          Text('Payment History', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(Icons.check_rounded, color: colorScheme.primary),
              ),
              title: const Text('Term 1 Fee'),
              subtitle: const Text('Paid on 15 June 2026'),
              trailing: const Text('₹25,000'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _feeRow(BuildContext context, String title, String amount) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(amount, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
