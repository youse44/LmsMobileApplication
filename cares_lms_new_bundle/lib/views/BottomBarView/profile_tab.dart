import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:cares_lms_new/services/lms_store.dart';
import 'package:cares_lms_new/views/Authentication/LoginScreen/login_screen.dart';

class ProfileTab extends StatefulWidget {
  final bool isInstructor;

  const ProfileTab({super.key, required this.isInstructor});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late TextEditingController _name;

  @override
  void initState() {
    super.initState();
    final u = LmsStore.instance.currentUser;
    _name = TextEditingController(text: u?.name ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = LmsStore.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Not signed in')));

    final primary = widget.isInstructor ? Colors.deepOrange.shade800 : const Color(0xFF3949AB);
    final avatarPath = user.avatarPath;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 28),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _pickAvatar,
                      child: CircleAvatar(
                        radius: 52,
                        backgroundColor: Colors.white,
                        backgroundImage:
                            avatarPath != null && File(avatarPath).existsSync()
                                ? FileImage(File(avatarPath))
                                : null,
                        child: avatarPath == null || !File(avatarPath).existsSync()
                            ? Icon(Icons.person, size: 56, color: primary)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _pickAvatar,
                      child: const Text('Change photo', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Display name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (!widget.isInstructor && user.studentId != null) ...[
                    const SizedBox(height: 16),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Student ID',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(user.studentId!),
                    ),
                  ],
                  if (!widget.isInstructor && user.classYear != null) ...[
                    const SizedBox(height: 16),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Class / year',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(user.classYear!),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    user.email,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () async {
                      await LmsStore.instance.updateProfile(
                        userId: user.id,
                        name: _name.text.trim(),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile saved')),
                      );
                      setState(() {});
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Save name'),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await LmsStore.instance.logout();
                      Get.offAll(() => const LoginScreen());
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Log out'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAvatar() async {
    final user = LmsStore.instance.currentUser;
    if (user == null) return;

    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img == null) return;
    final path = await LmsStore.instance.persistImageFromPath(img.path);
    if (path == null) return;
    await LmsStore.instance.updateProfile(userId: user.id, avatarPath: path);
    setState(() {});
  }
}
