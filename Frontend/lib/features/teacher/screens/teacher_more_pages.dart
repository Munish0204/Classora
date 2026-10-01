import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_localizations.dart';
import '../../../app/language_provider.dart';
import '../../../core/services/api_service.dart';
import '../../auth/screens/change_password_screen.dart';
import '../../student/screens/language/language_screen.dart';

String _localized(BuildContext context, String key) => AppLocalizations.text(
      key,
      context.read<LanguageProvider>().languageCode,
    );

class TeacherInfoPage extends StatelessWidget {
  const TeacherInfoPage({super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF7F8FC),
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(message, textAlign: TextAlign.center),
          ),
        ),
      );
}

class TeacherAcademicCalendarScreen extends StatefulWidget {
  const TeacherAcademicCalendarScreen({super.key});

  @override
  State<TeacherAcademicCalendarScreen> createState() =>
      _TeacherAcademicCalendarScreenState();
}

class _TeacherAcademicCalendarScreenState
    extends State<TeacherAcademicCalendarScreen> {
  DateTime focusedMonth = DateTime.now();
  DateTime selectedDate = DateTime.now();
  List<Map<String, dynamic>> events = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() => isLoading = true);
    try {
      final month = DateFormat('yyyy-MM').format(focusedMonth);
      final response = await ApiService.get(
        '/academic-calendar?month=$month',
      );
      final rows = response['events'];
      if (response['success'] != true || rows is! List) {
        throw Exception(response['message'] ?? 'Failed to load calendar');
      }
      if (!mounted) return;
      setState(() {
        events = rows
            .whereType<Map>()
            .map((event) => Map<String, dynamic>.from(event))
            .toList();
      });
    } catch (error) {
      debugPrint('Load calendar error: $error');
      if (mounted) _showMessage('Unable to load calendar events');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _changeMonth(int offset) async {
    setState(() {
      focusedMonth = DateTime(focusedMonth.year, focusedMonth.month + offset);
      selectedDate = DateTime(focusedMonth.year, focusedMonth.month, 1);
    });
    await _loadEvents();
  }

  Future<void> _addEvent() async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    var type = 'event';
    var startDate = selectedDate;
    var endDate = selectedDate;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, updateDialog) => AlertDialog(
          title: Text(_localized(context, 'add_calendar_event')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(labelText: _localized(context, 'event_title')),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(labelText: _localized(context, 'description')),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: InputDecoration(labelText: _localized(context, 'event_type')),
                  items: [
                    DropdownMenuItem(value: 'event', child: Text(_localized(context, 'school_event'))),
                    DropdownMenuItem(value: 'exam', child: Text(_localized(context, 'examination'))),
                    DropdownMenuItem(value: 'holiday', child: Text(_localized(context, 'holiday'))),
                    DropdownMenuItem(value: 'term', child: Text(_localized(context, 'term'))),
                    DropdownMenuItem(value: 'other', child: Text(_localized(context, 'other'))),
                  ],
                  onChanged: (value) {
                    if (value != null) updateDialog(() => type = value);
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: startDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            updateDialog(() {
                              startDate = picked;
                              if (endDate.isBefore(startDate)) endDate = startDate;
                            });
                          }
                        },
                        icon: const Icon(Icons.event_outlined),
                        label: Text(DateFormat('d MMM yyyy').format(startDate)),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: endDate,
                            firstDate: startDate,
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) updateDialog(() => endDate = picked);
                        },
                        icon: const Icon(Icons.event_available_outlined),
                        label: Text(DateFormat('d MMM yyyy').format(endDate)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final title = titleController.text.trim();
                if (title.isEmpty) return;
                try {
                  final response = await ApiService.post('/academic-calendar', {
                    'title': title,
                    'description': descriptionController.text.trim(),
                    'type': type,
                    'startDate': startDate.toIso8601String(),
                    'endDate': endDate.toIso8601String(),
                  });
                  if (response['success'] != true) {
                    throw Exception(response['message'] ?? 'Could not save event');
                  }
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  if (mounted) {
                    _showMessage('Calendar event saved');
                    await _loadEvents();
                  }
                } catch (error) {
                  if (mounted) _showMessage('Unable to save calendar event');
                  debugPrint('Save calendar event error: $error');
                }
              },
              child: Text(_localized(context, 'save')),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    descriptionController.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    final daysInMonth = DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingDays = DateTime(focusedMonth.year, focusedMonth.month, 1).weekday % 7;
    final calendarCells = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;
    final selectedEvents = events.where((event) {
      final start = DateTime.tryParse(event['startDate']?.toString() ?? '');
      return start != null &&
          start.year == selectedDate.year &&
          start.month == selectedDate.month &&
          start.day == selectedDate.day;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_localized(context, 'academic_calendar')),
        actions: [
          IconButton(
            tooltip: _localized(context, 'add_calendar_event'),
            onPressed: _addEvent,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadEvents,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            _calendarCard(leadingDays, daysInMonth, calendarCells),
            const SizedBox(height: 24),
            Text(
              DateUtils.isSameDay(selectedDate, DateTime.now())
                  ? _localized(context, 'events_today')
                  : '${_localized(context, 'events_on')} ${DateFormat('d MMM').format(selectedDate)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (selectedEvents.isEmpty)
              _emptyCalendarState()
            else
              ...selectedEvents.map(_eventCard),
            if (!isLoading && events.isNotEmpty) ...[
              const SizedBox(height: 14),
                Text(_localized(context, 'all_this_month'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              ...events.map(_eventCard),
            ],
          ],
        ),
      ),
    );
  }

  Widget _calendarCard(int leadingDays, int daysInMonth, int cellCount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Center(
                  child: Text(DateFormat('MMMM yyyy').format(focusedMonth),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              'S', 'M', 'T', 'W', 'T', 'F', 'S',
            ].map((day) => Expanded(
              child: Center(
                child: Text(day, style: const TextStyle(color: Color(0xFF737982), fontSize: 12)),
              ),
            )).toList(),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cellCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 40,
            ),
            itemBuilder: (context, index) {
              final day = index - leadingDays + 1;
              if (day < 1 || day > daysInMonth) return const SizedBox.shrink();
              final date = DateTime(focusedMonth.year, focusedMonth.month, day);
              final hasEvent = events.any((event) {
                final start = DateTime.tryParse(event['startDate']?.toString() ?? '');
                return start != null && DateUtils.isSameDay(start, date);
              });
              final selected = DateUtils.isSameDay(date, selectedDate);
              return InkWell(
                onTap: () => setState(() => selectedDate = date),
                borderRadius: BorderRadius.circular(22),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFF5663A4) : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Text('$day', style: TextStyle(
                        color: selected ? Colors.white : const Color(0xFF25272C),
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      )),
                    ),
                    if (hasEvent)
                      Container(width: 4, height: 4,
                          decoration: const BoxDecoration(color: Color(0xFF5663A4), shape: BoxShape.circle)),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _emptyCalendarState() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Center(child: Text(_localized(context, 'no_events_for_date'))),
      );

  Widget _eventCard(Map<String, dynamic> event) {
    final start = DateTime.tryParse(event['startDate']?.toString() ?? '') ?? DateTime.now();
    final type = event['type']?.toString() ?? 'event';
    final icon = switch (type) {
      'exam' => Icons.assignment_outlined,
      'holiday' => Icons.event_available_outlined,
      'term' => Icons.school_outlined,
      _ => Icons.groups_outlined,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FF),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: const Color(0xFF5663A4)),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 46,
            child: Column(
              children: [
                Text('${start.day}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text(DateFormat('MMM').format(start), style: const TextStyle(fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event['title']?.toString() ?? '',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 3),
                Text(DateFormat('EEEE').format(start),
                    style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 2),
                Text(_localized(context, type),
                    style: const TextStyle(fontSize: 11, color: Color(0xFF70779A))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TeacherMessagesScreen extends StatefulWidget {
  const TeacherMessagesScreen({super.key});

  @override
  State<TeacherMessagesScreen> createState() => _TeacherMessagesScreenState();
}

class _TeacherMessagesScreenState extends State<TeacherMessagesScreen> {
  static const String allStudentsOption = '__all_students__';
  final standards = List.generate(12, (index) => '${index + 1}');
  final sections = const ['A', 'B', 'C', 'D'];
  final subjectController = TextEditingController();
  final bodyController = TextEditingController();
  String selectedStandard = '1';
  String selectedSection = 'A';
  String? selectedStudentId;
  List<Map<String, dynamic>> students = [];
  List<Map<String, dynamic>> sentMessages = [];
  bool isLoadingStudents = false;
  bool isLoadingMessages = false;
  bool isSending = false;

  @override
  void initState() {
    super.initState();
    _loadStudents();
    _loadSentMessages();
  }

  @override
  void dispose() {
    subjectController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    setState(() {
      isLoadingStudents = true;
      selectedStudentId = null;
    });
    try {
      final response = await ApiService.get(
        '/students/class?standard=${Uri.encodeQueryComponent(selectedStandard)}'
        '&section=${Uri.encodeQueryComponent(selectedSection)}',
      );
      final rows = response['students'];
      if (response['success'] != true || rows is! List) {
        throw Exception(response['message'] ?? 'Failed to load students');
      }
      if (!mounted) return;
      setState(() {
        students = rows.whereType<Map>().map((row) => Map<String, dynamic>.from(row)).toList();
        selectedStudentId = null;
      });
    } catch (error) {
      debugPrint('Load message recipients error: $error');
      if (mounted) _showMessage('Unable to load students');
    } finally {
      if (mounted) setState(() => isLoadingStudents = false);
    }
  }

  Future<void> _loadSentMessages() async {
    setState(() => isLoadingMessages = true);
    try {
      final responses = await Future.wait([
        ApiService.get('/messages/sent'),
        ApiService.get('/announcements/staff'),
      ]);
      final messageRows = responses[0]['messages'];
      final announcementRows = responses[1]['announcements'];
      if (responses[0]['success'] != true || messageRows is! List ||
          responses[1]['success'] != true || announcementRows is! List) {
        throw Exception('Failed to load sent messages');
      }
      if (!mounted) return;
      setState(() {
        final directMessages = messageRows.whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row));
        final announcements = announcementRows.whereType<Map>()
            .where((row) => row['sendToAll'] == true)
            .map((row) {
              final announcement = Map<String, dynamic>.from(row);
              return <String, dynamic>{
                ...announcement,
                'recipient': {'name': _localized(context, 'all_students')},
                'subject': announcement['title'],
                'body': announcement['message'],
                'isAnnouncement': true,
              };
            });
        sentMessages = [...directMessages, ...announcements]
          ..sort((left, right) =>
              (right['createdAt']?.toString() ?? '')
                  .compareTo(left['createdAt']?.toString() ?? ''));
      });
    } catch (error) {
      debugPrint('Load sent messages error: $error');
    } finally {
      if (mounted) setState(() => isLoadingMessages = false);
    }
  }

  Future<void> _sendMessage() async {
    if (selectedStudentId == null || bodyController.text.trim().isEmpty) {
      _showMessage('Select a student and enter a message');
      return;
    }
    final sendAnnouncement = selectedStudentId == allStudentsOption;
    final subject = subjectController.text.trim();
    if (sendAnnouncement && subject.isEmpty) {
      _showMessage('Enter an announcement title');
      return;
    }
    setState(() => isSending = true);
    try {
      final response = sendAnnouncement
          ? await ApiService.post('/announcements', {
              'title': subject,
              'message': bodyController.text.trim(),
              'targetClasses': <Map<String, String>>[],
              'sendToAll': true,
            })
          : await ApiService.post('/messages', {
              'recipientId': selectedStudentId,
              'subject': subject,
              'body': bodyController.text.trim(),
            });
      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Failed to send message');
      }
      if (!mounted) return;
      subjectController.clear();
      bodyController.clear();
      _showMessage(_localized(
        context,
        sendAnnouncement ? 'announcement_sent_all' : 'message_sent_to_student',
      ));
      await _loadSentMessages();
    } catch (error) {
      debugPrint('Send student message error: $error');
      if (mounted) _showMessage('Unable to send message');
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        title: Text(_localized(context, 'messages')),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(_localized(context, 'new_message'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _selector('Class', selectedStandard, standards, (value) {
                if (value == null) return;
                setState(() => selectedStandard = value);
                _loadStudents();
              })),
              const SizedBox(width: 10),
              Expanded(child: _selector('Section', selectedSection, sections, (value) {
                if (value == null) return;
                setState(() => selectedSection = value);
                _loadStudents();
              })),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: selectedStudentId,
            isExpanded: true,
            decoration: _inputDecoration(_localized(context, 'student_recipient')),
            items: students.map((student) {
              final id = student['_id']?.toString() ?? '';
              return DropdownMenuItem(
                value: id,
                child: Text('${student['name'] ?? 'Student'} · Roll ${student['rollNumber'] ?? '-'}',
                    overflow: TextOverflow.ellipsis),
              );
            }).toList()
              ..insert(
                0,
                DropdownMenuItem<String>(
                  value: allStudentsOption,
                  child: Text(_localized(context, 'all_students')),
                ),
              ),
            onChanged: isLoadingStudents || students.isEmpty
                ? (isLoadingStudents ? null : (value) {
                    if (value == allStudentsOption) {
                      setState(() => selectedStudentId = value);
                    }
                  })
                : (value) => setState(() => selectedStudentId = value),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: subjectController,
            decoration: _inputDecoration(_localized(
              context,
              selectedStudentId == allStudentsOption
                  ? 'announcement_title'
                  : 'subject_optional',
            )),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: bodyController,
            maxLines: 4,
            decoration: _inputDecoration(_localized(context, 'message')),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
                onPressed: isSending || isLoadingStudents ||
                    (students.isEmpty && selectedStudentId != allStudentsOption)
                  ? null
                  : _sendMessage,
              icon: isSending
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_outlined),
                label: Text(isSending
                  ? 'Sending...'
                  : _localized(context, selectedStudentId == allStudentsOption
                    ? 'send_announcement_to_all'
                    : 'send_to_student')),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF315FD5),
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(_localized(context, 'sent_messages'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (isLoadingMessages)
            const Center(child: Padding(
              padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else if (sentMessages.isEmpty)
            ListTile(title: Text(_localized(context, 'no_messages_sent')))
          else
            ...sentMessages.map(_messageCard),
        ],
      ),
    );
  }

  Widget _selector(String label, String value, List<String> values,
      ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: _inputDecoration(label),
      items: values.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
    );
  }

  InputDecoration _inputDecoration(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: Color(0xFFE1E3E8)),
        ),
      );

  Widget _messageCard(Map<String, dynamic> message) {
    final recipient = message['recipient'];
    final name = recipient is Map ? recipient['name']?.toString() ?? 'Student' : 'Student';
    final sentAt = DateTime.tryParse(message['createdAt']?.toString() ?? '');
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFEAF0FF),
            child: Text(name.isEmpty ? 'S' : name[0].toUpperCase(),
                style: const TextStyle(color: Color(0xFF5663A4))),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                if ((message['subject']?.toString() ?? '').isNotEmpty)
                  Text(message['subject'].toString(),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                Text(message['body']?.toString() ?? '', maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF656A72))),
              ],
            ),
          ),
          if (sentAt != null)
            Text(DateFormat('d MMM').format(sentAt),
                style: const TextStyle(fontSize: 10, color: Color(0xFF858A93))),
        ],
      ),
    );
  }
}

class TeacherHelpSupportScreen extends StatelessWidget {
  const TeacherHelpSupportScreen({super.key});

  Future<void> _openUri(BuildContext context, Uri uri) async {
    if (!await launchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open this support option')),
      );
    }
  }

  void _showFaq(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: const [
          Text('Frequently Asked Questions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          SizedBox(height: 12),
          _FaqTile(question: 'How do I mark attendance?',
              answer: 'Open Attendance, choose a class and section, then save attendance.'),
          _FaqTile(question: 'How do I enter exam marks?',
              answer: 'Open Exams, select the exam and student, enter the mark, then save.'),
          _FaqTile(question: 'How do I share a study material?',
              answer: 'Open Study Materials, select a class, section and subject, then upload a file.'),
        ],
      ),
    );
  }

  void _reportProblem(BuildContext context) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Report a Problem'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Describe the issue'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please email support with the issue details.')),
              );
              controller.dispose();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        centerTitle: true,
        title: Text(_localized(context, 'help_support')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(_localized(context, 'how_can_we_help'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
            _supportTile(Icons.chat_bubble_outline, _localized(context, 'faq'),
              _localized(context, 'faq_subtitle'), () => _showFaq(context)),
            _supportTile(Icons.chat_bubble_outline, _localized(context, 'contact_support'),
              _localized(context, 'chat_support'), () => _openUri(context, Uri.parse('mailto:support@classora.com'))),
            _supportTile(Icons.mail_outline, _localized(context, 'email_support'), _localized(context, 'send_email'),
              () => _openUri(context, Uri.parse('mailto:support@classora.com'))),
            _supportTile(Icons.warning_amber_outlined, _localized(context, 'report_problem'),
              _localized(context, 'tell_issue'), () => _reportProblem(context)),
        ],
      ),
    );
  }

  Widget _supportTile(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: ListTile(
        onTap: onTap,
        minVerticalPadding: 17,
        leading: Icon(icon, color: const Color(0xFF5663A4), size: 24),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) => ExpansionTile(
        title: Text(question),
        children: [Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Text(answer),
        )],
      );
}

class TeacherSettingsScreen extends StatefulWidget {
  const TeacherSettingsScreen({super.key});

  @override
  State<TeacherSettingsScreen> createState() => _TeacherSettingsScreenState();
}

class _TeacherSettingsScreenState extends State<TeacherSettingsScreen> {
  bool notifications = true;

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    String text(String key) =>
        AppLocalizations.text(key, language.languageCode);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        centerTitle: true,
        title: Text(text('settings')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _section(text('preferences'), [
            SwitchListTile(
              value: notifications,
              onChanged: (value) => setState(() => notifications = value),
              secondary: _iconBox(Icons.notifications_none),
              title: Text(text('notifications'), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(text('manage_notifications')),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: _iconBox(Icons.language_outlined),
              title: Text(text('language'), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(language.languageName),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LanguageScreen()),
              ),
            ),
          ]),
          const SizedBox(height: 18),
          _section(text('account'), [
            _settingsLink(
              Icons.lock_outline,
              text('change_password'),
              text('update_password'),
              context,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
              ),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _settingsLink(Icons.shield_outlined, text('privacy_security'), text('manage_security'), context),
          ]),
          const SizedBox(height: 18),
          _section(text('about_section'), [
            _settingsLink(Icons.info_outline, text('about'), text('about_version'), context),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _settingsLink(Icons.description_outlined, text('terms'), '', context),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _settingsLink(Icons.privacy_tip_outlined, text('privacy_policy'), '', context),
          ]),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE1E3E8)),
            ),
            child: Column(children: children),
          ),
        ],
      );

  Widget _iconBox(IconData icon) => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF3FF),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, color: const Color(0xFF60718A)),
      );

  Widget _settingsLink(
    IconData icon,
    String title,
    String subtitle,
    BuildContext context, {
    VoidCallback? onTap,
  }) =>
      ListTile(
        onTap: onTap ?? () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(subtitle.isEmpty ? title : subtitle),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
          ),
        ),
        leading: _iconBox(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      );
}