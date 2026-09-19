import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final List<Map<String, dynamic>> announcements = [
    {
      'title': 'Parent-Teacher Meeting',
      'description':
          'The Parent-Teacher Meeting will be conducted this Saturday. Parents are requested to attend the meeting.',
      'date': '18 Sep 2026',
      'time': '10:00 AM',
      'type': 'School',
      'icon': Icons.groups_rounded,
    },
    {
      'title': 'Mathematics Exam',
      'description':
          'The Mathematics internal examination will be conducted next week. Students are requested to prepare accordingly.',
      'date': '20 Sep 2026',
      'time': '09:00 AM',
      'type': 'Exam',
      'icon': Icons.assignment_rounded,
    },
    {
      'title': 'School Holiday',
      'description':
          'The school will remain closed on the upcoming public holiday.',
      'date': '22 Sep 2026',
      'time': 'All Day',
      'type': 'Holiday',
      'icon': Icons.event_rounded,
    },
    {
      'title': 'Science Project Submission',
      'description':
          'Students must submit their Science project before the submission deadline.',
      'date': '25 Sep 2026',
      'time': '04:00 PM',
      'type': 'Academic',
      'icon': Icons.science_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF20293A),
            size: 20,
          ),
        ),
        title: Text(
          AppLocalizations.text('announcements', language.languageCode),
          style: TextStyle(
            color: Color(0xFF20293A),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => setState(() {}),
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFF485AC5),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: announcements.isEmpty
            ? _emptyState()
            : RefreshIndicator(
                onRefresh: _refreshAnnouncements,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                  itemCount: announcements.length,
                  itemBuilder: (context, index) {
                    return _announcementCard(announcements[index]);
                  },
                ),
              ),
      ),
    );
  }

  Widget _announcementCard(Map<String, dynamic> announcement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4E9F1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showAnnouncementDetails(announcement),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF0FF),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      announcement['icon'] as IconData,
                      color: const Color(0xFF485AC5),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          announcement['title'] as String,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF20293A),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF0FF),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            announcement['type'] as String,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF485AC5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF9AA2AF),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                announcement['description'] as String,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Color(0xFF687386),
                ),
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFE9EDF3)),
              const SizedBox(height: 12),
              _dateTimeRow(announcement),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dateTimeRow(Map<String, dynamic> announcement) {
    return Row(
      children: [
        const Icon(
          Icons.calendar_today_outlined,
          size: 15,
          color: Color(0xFF8A93A2),
        ),
        const SizedBox(width: 6),
        Text(
          announcement['date'] as String,
          style: const TextStyle(fontSize: 11, color: Color(0xFF7A8394)),
        ),
        const SizedBox(width: 15),
        const Icon(
          Icons.access_time_rounded,
          size: 15,
          color: Color(0xFF8A93A2),
        ),
        const SizedBox(width: 6),
        Text(
          announcement['time'] as String,
          style: const TextStyle(fontSize: 11, color: Color(0xFF7A8394)),
        ),
      ],
    );
  }

  void _showAnnouncementDetails(Map<String, dynamic> announcement) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5DAE2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF0FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        announcement['icon'] as IconData,
                        color: const Color(0xFF485AC5),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        announcement['title'] as String,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF20293A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  announcement['description'] as String,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: Color(0xFF687386),
                  ),
                ),
                const SizedBox(height: 20),
                _dateTimeRow(announcement),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF485AC5),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0FF),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.campaign_outlined,
                size: 42,
                color: Color(0xFF485AC5),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Announcements',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF20293A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'There are no new announcements right now.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF7A8394)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshAnnouncements() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (mounted) setState(() {});
  }
}
