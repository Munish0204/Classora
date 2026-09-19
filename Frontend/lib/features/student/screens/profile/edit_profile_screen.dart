import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final Map<String, dynamic> profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _schoolController = TextEditingController();
  final _classController = TextEditingController();
  final _rollNumberController = TextEditingController();
  final _academicYearController = TextEditingController();

  String? _profileImage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = _value('name');
    _phoneController.text = _value('phone');
    _schoolController.text = _value('schoolName');
    _classController.text = _value('className');
    _rollNumberController.text = _value('rollNumber');
    _academicYearController.text = _value('academicYear');
    _profileImage = _value('profileImage');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _schoolController.dispose();
    _classController.dispose();
    _rollNumberController.dispose();
    _academicYearController.dispose();
    super.dispose();
  }

  String _value(String key) => widget.profile[key]?.toString() ?? '';

  Future<void> _pickProfileImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 800,
    );
    if (image == null) return;

    final bytes = await image.readAsBytes();
    final extension =
        image.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
    setState(() {
      _profileImage = 'data:image/$extension;base64,${base64Encode(bytes)}';
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final response = await ApiService.put(AppConstants.meEndpoint, {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'schoolName': _schoolController.text.trim(),
        'className': _classController.text.trim(),
        'rollNumber': _rollNumberController.text.trim(),
        'academicYear': _academicYearController.text.trim(),
        'profileImage': _profileImage ?? '',
      });

      if (!mounted) return;
      Navigator.pop(context, response['user']);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4E9F1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4E9F1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF485AC5), width: 1.5),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        decoration: _decoration(label, icon),
        validator: label == 'Full Name'
            ? (value) =>
                value == null || value.trim().isEmpty ? 'Enter your name' : null
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        elevation: 0,
        title: const Text('Edit Profile'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickProfileImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundColor: const Color(0xFFE5EDFF),
                      backgroundImage:
                          _profileImage == null || _profileImage!.isEmpty
                              ? null
                              : _imageProvider(_profileImage!),
                      child: _profileImage == null || _profileImage!.isEmpty
                          ? const Icon(Icons.person_rounded,
                              size: 55, color: Color(0xFF485AC5))
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFF485AC5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt_rounded,
                            color: Colors.white, size: 17),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text('Tap the photo to change it',
                  style: TextStyle(color: Color(0xFF737E90), fontSize: 12)),
            ),
            const SizedBox(height: 24),
            _field(_nameController, 'Full Name', Icons.person_outline_rounded),
            _field(_phoneController, 'Phone', Icons.phone_outlined),
            _field(_schoolController, 'School', Icons.school_outlined),
            _field(_classController, 'Class', Icons.class_outlined),
            _field(_rollNumberController, 'Roll Number', Icons.badge_outlined),
            _field(_academicYearController, 'Academic Year',
                Icons.calendar_month_outlined),
            const SizedBox(height: 8),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF485AC5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Changes',
                        style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider<Object> _imageProvider(String image) {
    if (image.startsWith('data:image/')) {
      return MemoryImage(base64Decode(image.split(',').last));
    }
    return NetworkImage(image);
  }
}
