import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../../app/app_localizations.dart';
import '../../../app/language_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';

class TeacherAnnouncementsScreen extends StatefulWidget {
  const TeacherAnnouncementsScreen({super.key});

  @override
  State<TeacherAnnouncementsScreen> createState() =>
      _TeacherAnnouncementsScreenState();
}

class _TeacherAnnouncementsScreenState extends State<TeacherAnnouncementsScreen> {
  final titleController = TextEditingController();
  final messageController = TextEditingController();
  final standards = List.generate(12, (index) => '${index + 1}');
  final sections = const ['A', 'B', 'C', 'D'];

  int selectedTab = 0;
  String selectedStandard = '10';
  String selectedSection = 'A';
  final Set<String> targetClasses = {};
  bool sendToAll = false;
  bool isPublishing = false;
  bool isLoadingSent = true;
  bool isLoadingSchool = true;
  PlatformFile? selectedFile;
  List<Map<String, dynamic>> sentAnnouncements = [];
  List<Map<String, dynamic>> schoolUpdates = [];

  @override
  void initState() {
    super.initState();
    _loadSentAnnouncements();
    _loadSchoolUpdates();
  }

  @override
  void dispose() {
    titleController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> _loadSentAnnouncements() async {
    setState(() => isLoadingSent = true);
    try {
      final response = await ApiService.get('/announcements/staff');
      final rows = response['announcements'];
      if (response['success'] != true || rows is! List) {
        throw Exception(response['message'] ?? 'Failed to load announcements');
      }
      if (!mounted) return;
      setState(() {
        sentAnnouncements = rows.whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row)).toList();
      });
    } catch (error) {
      debugPrint('Load sent announcements error: $error');
      if (mounted) _showMessage('Unable to load sent announcements');
    } finally {
      if (mounted) setState(() => isLoadingSent = false);
    }
  }

  Future<void> _loadSchoolUpdates() async {
    setState(() => isLoadingSchool = true);
    try {
      final response = await ApiService.get('/announcements/school-updates');
      final rows = response['announcements'];
      if (response['success'] != true || rows is! List) {
        throw Exception(response['message'] ?? 'Failed to load school updates');
      }
      if (!mounted) return;
      setState(() {
        schoolUpdates = rows.whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row)).toList();
      });
    } catch (error) {
      debugPrint('Load school updates error: $error');
    } finally {
      if (mounted) setState(() => isLoadingSchool = false);
    }
  }

  Future<void> _selectAttachment() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'jpg', 'jpeg', 'png'],
    );
    if (result.isNotEmpty && mounted) {
      setState(() => selectedFile = result.first);
    }
  }

  void _addTarget() {
    setState(() {
      targetClasses.add('$selectedStandard-$selectedSection');
      sendToAll = false;
    });
  }

  Future<void> _publishAnnouncement() async {
    final title = titleController.text.trim();
    final message = messageController.text.trim();
    if (title.isEmpty || message.isEmpty) {
      _showMessage(title.isEmpty ? 'Please enter an announcement title' : 'Please enter a message');
      return;
    }
    if (!sendToAll && targetClasses.isEmpty) {
      _showMessage('Select at least one class or choose all classes');
      return;
    }

    setState(() => isPublishing = true);
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) throw Exception('Please sign in again');
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConstants.baseUrl}/announcements'),
      )..headers['Authorization'] = 'Bearer $token';

      request.fields['title'] = title;
      request.fields['message'] = message;
      request.fields['sendToAll'] = sendToAll.toString();
      request.fields['targetClasses'] = jsonEncode(targetClasses.map((target) {
        final parts = target.split('-');
        return {'className': parts.first, 'section': parts.last};
      }).toList());

      if (selectedFile != null) {
        final path = selectedFile!.path;
        if (path == null) throw Exception('Selected attachment has no local path');
        request.files.add(await http.MultipartFile.fromPath(
          'attachment',
          path,
          filename: selectedFile!.name,
        ));
      }

      final streamed = await request.send();
      final body = await streamed.stream.bytesToString();
      final response = jsonDecode(body);
      if (streamed.statusCode != 201 || response['success'] != true) {
        throw Exception(response['message'] ?? 'Failed to publish announcement');
      }

      if (!mounted) return;
      titleController.clear();
      messageController.clear();
      setState(() {
        targetClasses.clear();
        sendToAll = false;
        selectedFile = null;
        selectedTab = 1;
      });
      _showMessage('Announcement published');
      await _loadSentAnnouncements();
    } catch (error) {
      debugPrint('Publish announcement error: $error');
      if (mounted) _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => isPublishing = false);
    }
  }

  Future<void> _deleteAnnouncement(Map<String, dynamic> announcement) async {
    final id = announcement['_id']?.toString();
    if (id == null || id.isEmpty) return;
    try {
      await ApiService.delete('/announcements/$id');
      if (!mounted) return;
      _showMessage('Announcement deleted');
      await _loadSentAnnouncements();
    } catch (error) {
      if (mounted) _showMessage('Unable to delete announcement');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.watch<LanguageProvider>().languageCode;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Announcements'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  _tab('Create', 0),
                  const SizedBox(width: 6),
                  _tab('Sent', 1),
                  const SizedBox(width: 6),
                  _tab('School Updates', 2),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: selectedTab == 0
                  ? _createPage(languageCode)
                  : selectedTab == 1
                      ? _listPage(sentAnnouncements, isLoadingSent, sent: true)
                      : _listPage(schoolUpdates, isLoadingSchool),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(String title, int index) {
    final selected = selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => selectedTab = index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF315FD5) : const Color(0xFFEFF1F5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(title, style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF777C84),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          )),
        ),
      ),
    );
  }

  Widget _createPage(String languageCode) {
    final selectedClass = '$selectedStandard-$selectedSection';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      children: [
        _label('Title'),
        const SizedBox(height: 6),
        TextField(
          controller: titleController,
          decoration: _decoration('Enter announcement title'),
        ),
        const SizedBox(height: 14),
        _label('Message'),
        const SizedBox(height: 6),
        TextField(
          controller: messageController,
          minLines: 3,
          maxLines: 5,
          decoration: _decoration('Enter message...'),
        ),
        const SizedBox(height: 16),
        _label('Send To'),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(AppLocalizations.text('all_students', languageCode)),
          value: sendToAll,
          onChanged: (value) => setState(() {
            sendToAll = value ?? false;
            if (sendToAll) targetClasses.clear();
          }),
        ),
        if (!sendToAll) ...[
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: selectedStandard,
                  decoration: _decoration('Class'),
                  items: standards.map((value) => DropdownMenuItem(
                    value: value,
                    child: Text(value),
                  )).toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => selectedStandard = value);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: selectedSection,
                  decoration: _decoration('Section'),
                  items: sections.map((value) => DropdownMenuItem(
                    value: value,
                    child: Text(value),
                  )).toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => selectedSection = value);
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Add class',
                onPressed: targetClasses.contains(selectedClass) ? null : _addTarget,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: targetClasses.map((target) => InputChip(
              label: Text('Class $target'),
              onDeleted: () => setState(() => targetClasses.remove(target)),
            )).toList(),
          ),
        ],
        const SizedBox(height: 14),
        _label('Attachment (Optional)'),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: _selectAttachment,
          icon: const Icon(Icons.attach_file),
          label: Text(selectedFile?.name ?? 'Add File'),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 48,
          child: FilledButton(
            onPressed: isPublishing ? null : _publishAnnouncement,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF315FD5),
              foregroundColor: Colors.white,
            ),
            child: isPublishing
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Publish Announcement'),
          ),
        ),
      ],
    );
  }

  Widget _listPage(List<Map<String, dynamic>> items, bool loading, {bool sent = false}) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (items.isEmpty) {
      return Center(
        child: Text(sent ? 'No announcements sent yet' : 'No school-wide updates yet'),
      );
    }
    return RefreshIndicator(
      onRefresh: sent ? _loadSentAnnouncements : _loadSchoolUpdates,
      child: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final targets = (item['targetClasses'] as List? ?? [])
              .whereType<Map>()
              .map((target) => '${target['className']}-${target['section']}')
              .join(', ');
          final targetLabel = item['sendToAll'] == true ? 'All Classes' : targets;
          final createdAt = DateTime.tryParse(item['createdAt']?.toString() ?? '');
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(item['title']?.toString() ?? '',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                    if (sent)
                      IconButton(
                        tooltip: 'Delete announcement',
                        onPressed: () => _deleteAnnouncement(item),
                        icon: const Icon(Icons.delete_outline, color: Color(0xFFD95353)),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(item['message']?.toString() ?? '',
                    style: const TextStyle(fontSize: 12, height: 1.45, color: Color(0xFF687386))),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.groups_outlined, size: 15, color: Color(0xFF315FD5)),
                    const SizedBox(width: 5),
                    Expanded(child: Text(targetLabel,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF777D86)))),
                    if (createdAt != null)
                      Text('${createdAt.day}/${createdAt.month}/${createdAt.year}',
                          style: const TextStyle(fontSize: 10, color: Color(0xFF92969E))),
                  ],
                ),
                if ((item['attachmentName']?.toString() ?? '').isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(item['attachmentName'].toString(),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF315FD5))),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _label(String value) => Text(value,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600));

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE1E3E8)),
        ),
      );
}