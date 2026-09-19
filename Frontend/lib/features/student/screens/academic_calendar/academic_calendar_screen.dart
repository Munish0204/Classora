import 'package:flutter/material.dart';

class AcademicCalendarScreen extends StatefulWidget {
  const AcademicCalendarScreen({super.key});

  @override
  State<AcademicCalendarScreen> createState() => _AcademicCalendarScreenState();
}

class _AcademicCalendarScreenState extends State<AcademicCalendarScreen> {
  int selectedMonth = 8;

  final events = const [
    {
      'date': '18',
      'month': 'Sep',
      'day': 'Thursday',
      'title': 'Parent-Teacher Meeting',
      'type': 'School Event',
      'icon': Icons.groups_outlined,
    },
    {
      'date': '20',
      'month': 'Sep',
      'day': 'Saturday',
      'title': 'Mathematics Examination',
      'type': 'Examination',
      'icon': Icons.assignment_outlined,
    },
    {
      'date': '22',
      'month': 'Sep',
      'day': 'Monday',
      'title': 'School Holiday',
      'type': 'Holiday',
      'icon': Icons.event_available_outlined,
    },
    {
      'date': '25',
      'month': 'Sep',
      'day': 'Thursday',
      'title': 'Science Project Submission',
      'type': 'Academic',
      'icon': Icons.science_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Calendar'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCalendarHeader(),
          const SizedBox(height: 16),
          Text(
            'Upcoming Events',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          ...events.map(_buildEventCard),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'September 2026',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('S'), Text('M'), Text('T'), Text('W'),
                Text('T'), Text('F'), Text('S'),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _day('13'),
                _day('14'),
                _day('15'),
                _day('16'),
                _day('17'),
                _day('18', selected: true),
                _day('19'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _day(String day, {bool selected = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 35,
      height: 35,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? colorScheme.primary : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: Text(
        day,
        style: TextStyle(
          color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildEventCard(Map<String, Object> event) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(event['icon'] as IconData, color: colorScheme.primary),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 42,
              child: Column(
                children: [
                  Text(event['date'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(event['month'] as String, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event['title'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(event['day'] as String, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(event['type'] as String, style: TextStyle(fontSize: 10, color: colorScheme.primary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
