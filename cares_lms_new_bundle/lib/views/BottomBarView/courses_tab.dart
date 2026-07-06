import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:cares_lms_new/models/lms_models.dart';
import 'package:cares_lms_new/services/lms_store.dart';
import 'package:cares_lms_new/views/BottomBarView/subject_detail_screen.dart';

class CoursesTab extends StatefulWidget {
  final bool isInstructor;

  const CoursesTab({super.key, required this.isInstructor});

  @override
  State<CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends State<CoursesTab> {
  @override
  Widget build(BuildContext context) {
    final user = LmsStore.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Not signed in')));

    final primary = widget.isInstructor ? Colors.deepOrange.shade800 : const Color(0xFF3949AB);
    List<Subject> subjects;
    if (widget.isInstructor) {
      subjects = LmsStore.instance.subjectsForDoctor(user.id);
    } else {
      final cy = user.classYear;
      if (cy == null || cy.isEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Courses')),
          body: const Center(child: Text('Class/year is missing in your profile.')),
        );
      }
      subjects = LmsStore.instance.subjectsForStudentClass(cy);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(widget.isInstructor ? 'My subjects' : 'Courses'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      floatingActionButton: widget.isInstructor
          ? FloatingActionButton.extended(
              onPressed: () => _showAddSubject(context, user.id, primary),
              backgroundColor: primary,
              icon: const Icon(Icons.add),
              label: const Text('Add subject'),
            )
          : null,
      body: subjects.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  widget.isInstructor
                      ? 'No subjects yet. Tap Add subject to create one for a class/year.'
                      : 'No subjects for your class yet. Ask your instructor to add them.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemCount: subjects.length,
              itemBuilder: (context, i) {
                final s = subjects[i];
                return _SubjectTile(
                  subject: s,
                  primary: primary,
                  onTap: () async {
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SubjectDetailScreen(
                          subjectId: s.id,
                          isDoctorMode: widget.isInstructor,
                        ),
                      ),
                    );
                    setState(() {});
                  },
                );
              },
            ),
    );
  }

  Future<void> _showAddSubject(BuildContext context, String doctorId, Color primary) async {
    final titleCtrl = TextEditingController();
    final yearCtrl = TextEditingController();
    String? coverPath;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('New subject', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Subject title'),
                  ),
                  TextField(
                    controller: yearCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Class / year',
                      helperText: 'Must match what students enter at signup.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final img = await ImagePicker().pickImage(source: ImageSource.gallery);
                      if (img == null) return;
                      final path = await LmsStore.instance.persistImageFromPath(img.path);
                      setModal(() => coverPath = path);
                    },
                    icon: const Icon(Icons.image_outlined),
                    label: Text(coverPath == null ? 'Optional cover image' : 'Cover selected'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      final t = titleCtrl.text.trim();
                      final y = yearCtrl.text.trim();
                      if (t.isEmpty || y.isEmpty) return;
                      await LmsStore.instance.addSubject(
                        doctorId: doctorId,
                        title: t,
                        classYear: y,
                        coverImagePath: coverPath,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      setState(() {});
                    },
                    style: FilledButton.styleFrom(backgroundColor: primary),
                    child: const Text('Create subject'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    titleCtrl.dispose();
    yearCtrl.dispose();
  }
}

class _SubjectTile extends StatelessWidget {
  final Subject subject;
  final Color primary;
  final VoidCallback onTap;

  const _SubjectTile({
    required this.subject,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cover = subject.coverImagePath;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: cover != null
                    ? Image.file(
                        File(cover),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(primary),
                      )
                    : _placeholder(primary),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  Text(
                    subject.classYear,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(Color primary) {
    return Container(
      color: primary.withOpacity(0.12),
      child: Icon(Icons.menu_book_rounded, size: 48, color: primary),
    );
  }
}
