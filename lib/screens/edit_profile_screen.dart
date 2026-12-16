import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final about = TextEditingController();

  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  String? _savedPhotoPath;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please log in again.');
      }

      email.text = user.email ?? '';

      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = document.data() ?? {};

      name.text = data['name'] ?? user.displayName ?? '';
      about.text = data['about'] ?? '';
      _savedPhotoPath = data['photoPath'];

      if (_savedPhotoPath != null &&
          _savedPhotoPath!.isNotEmpty &&
          await File(_savedPhotoPath!).exists()) {
        _selectedImage = File(_savedPhotoPath!);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not load profile: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
        maxHeight: 1000,
      );

      if (image == null) return;

      final file = File(image.path);

      if (await file.length() > 5 * 1024 * 1024) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select an image smaller than 5 MB.'),
          ),
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        _selectedImage = file;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Image selection failed: $e')));
    }
  }

  Future<String?> _saveImageLocally() async {
    if (_selectedImage == null) {
      return _savedPhotoPath;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please log in again.');
    }

    final directory = await getApplicationDocumentsDirectory();

    final filePath = '${directory.path}/profile_${user.uid}.jpg';

    final savedFile = await _selectedImage!.copy(filePath);

    return savedFile.path;
  }

  Future<void> _saveProfile() async {
    if (name.text.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name must contain at least 2 characters.'),
        ),
      );
      return;
    }

    if (name.text.trim().length > 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot exceed 50 characters.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final photoPath = await _saveImageLocally();

      await _authService.updateProfile(
        name: name.text.trim(),
        about: about.text.trim(),
        photoPath: photoPath,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Profile update failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    about.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? profileImage;

    if (_selectedImage != null) {
      profileImage = FileImage(_selectedImage!);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(22),

              child: Column(
                children: [
                  const SizedBox(height: 15),

                  CircleAvatar(
                    radius: 55,
                    backgroundColor: AppColors.primaryLight,
                    backgroundImage: profileImage,
                    child: profileImage == null
                        ? const Icon(
                            Icons.person,
                            size: 60,
                            color: AppColors.primary,
                          )
                        : null,
                  ),

                  TextButton.icon(
                    onPressed: _isSaving ? null : _pickImage,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Change photo'),
                  ),

                  const SizedBox(height: 25),

                  CustomTextField(
                    hint: 'Full name',
                    icon: Icons.person_outline,
                    controller: name,
                  ),

                  const SizedBox(height: 16),

                  CustomTextField(
                    hint: 'Email',
                    icon: Icons.email_outlined,
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 8),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Email cannot be changed from this screen.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),

                  const SizedBox(height: 16),

                  CustomTextField(
                    hint: 'About',
                    icon: Icons.info_outline,
                    controller: about,
                  ),

                  const SizedBox(height: 25),

                  CustomButton(
                    text: _isSaving ? 'Saving...' : 'Save changes',
                    onPressed: _isSaving ? () {} : _saveProfile,
                  ),
                ],
              ),
            ),
    );
  }
}
