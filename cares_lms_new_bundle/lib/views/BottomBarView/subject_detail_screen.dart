import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;

import 'package:cares_lms_new/services/lms_store.dart';

class SubjectDetailScreen extends StatefulWidget {
  final String subjectId;
  final bool isDoctorMode;

  const SubjectDetailScreen({
    super.key,
    required this.subjectId,
    required this.isDoctorMode,
  });

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  void _reload() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final subject = LmsStore.instance.subjectById(widget.subjectId);
    if (subject == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Subject not found')));
    }

    final materials = LmsStore.instance.materialsForSubject(subject.id);
    final assignments = LmsStore.instance.assignmentsForSubject(subject.id);
    final primary = widget.isDoctorMode
        ? Colors.deepOrange.shade800
        : const Color(0xFF3949AB);

    return Scaffold(
      appBar: AppBar(
        title: Text(subject.title),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.isDoctorMode) ...[
            Text('Upload materials',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickMaterial(subject.id, 'lecture'),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Lecture file'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickMaterial(subject.id, 'sheet'),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('Sheet file'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _addAssignmentDialog(subject.id),
              icon: const Icon(Icons.assignment_outlined),
              label: const Text('New assignment & deadline'),
              style: FilledButton.styleFrom(backgroundColor: primary),
            ),
            const SizedBox(height: 24),
          ],
          Text(
            widget.isDoctorMode ? 'Lectures & sheets' : 'Lectures & sheets',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (materials.isEmpty)
            const Text('No files yet.', style: TextStyle(color: Colors.grey))
          else
            ...materials.map((m) => Card(
                  child: ListTile(
                    leading: Icon(
                      m.kind == 'sheet' ? Icons.description : Icons.slideshow,
                      color: primary,
                    ),
                    title: Text(m.title),
                    subtitle: Text(m.kind),
                    trailing: IconButton(
                      icon: const Icon(Icons.open_in_new),
                      onPressed: () => _openFile(m.filePath),
                    ),
                  ),
                )),
          const SizedBox(height: 24),
          Text('Assignments', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (assignments.isEmpty)
            const Text('No assignments.', style: TextStyle(color: Colors.grey))
          else
            ...assignments.map((a) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.schedule),
                    title: Text(a.title),
                    subtitle: Text(
                      'Due: ${DateFormat.yMMMd().add_jm().format(a.dueDate.toLocal())}',
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Future<void> _openFile(String path) async {
    final result = await OpenFile.open(path);
    if (result.type != ResultType.done) {
      // Optionally handle error, e.g., show a snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open file: ${result.message}')),
      );
    }
  }

  Future<void> _pickMaterial(String subjectId, String kind) async {
    final r = await FilePicker.platform.pickFiles(withData: false);
    if (r == null || r.files.single.path == null) return;
    final picked = r.files.single;
    final saved =
        await LmsStore.instance.persistFileFromPath(picked.path!, picked.name);
    if (saved == null) return;
    final title = p.basenameWithoutExtension(picked.name);
    await LmsStore.instance.addMaterial(
      subjectId: subjectId,
      title: title.isEmpty ? 'File' : title,
      filePath: saved,
      kind: kind,
    );
    _reload();
  }

  Future<void> _addAssignmentDialog(String subjectId) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime? due = DateTime.now().add(const Duration(days: 7));

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return AlertDialog(
              title: const Text('Assignment'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Description (optional)'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      title: Text(
                        due == null
                            ? 'Pick due date'
                            : DateFormat.yMMMd()
                                .add_jm()
                                .format(due!.toLocal()),
                      ),
                      trailing: const Icon(Icons.event),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          firstDate:
                              DateTime.now().subtract(const Duration(days: 1)),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365 * 2)),
                          initialDate: due ?? DateTime.now(),
                        );
                        if (d == null) return;
                        if (!context.mounted) return;
                        final t = await showTimePicker(
                          context: context,
                          initialTime:
                              TimeOfDay.fromDateTime(due ?? DateTime.now()),
                        );
                        setModal(() {
                          due = DateTime(
                            d.year,
                            d.month,
                            d.day,
                            t?.hour ?? 23,
                            t?.minute ?? 59,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                FilledButton(
                  onPressed: () async {
                    final t = titleCtrl.text.trim();
                    if (t.isEmpty || due == null) return;
                    await LmsStore.instance.addAssignment(
                      subjectId: subjectId,
                      title: t,
                      description: descCtrl.text.trim().isEmpty
                          ? null
                          : descCtrl.text.trim(),
                      dueDate: due!,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    _reload();
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    titleCtrl.dispose();
    descCtrl.dispose();
  }
}
