import 'package:flutter/material.dart';

import 'package:cares_lms_new/models/lms_models.dart';
import 'package:cares_lms_new/services/lms_store.dart';

class ScheduleTab extends StatefulWidget {
  final bool isInstructor;

  const ScheduleTab({super.key, required this.isInstructor});

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> {
  static const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  Widget build(BuildContext context) {
    final user = LmsStore.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Not signed in')));

    final primary = widget.isInstructor ? Colors.deepOrange.shade800 : const Color(0xFF3949AB);

    List<ScheduleEntry> entries;
    if (widget.isInstructor) {
      entries = LmsStore.instance.scheduleForDoctor(user.id);
    } else {
      final cy = user.classYear;
      if (cy == null || cy.isEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Schedule')),
          body: const Center(child: Text('Class/year missing.')),
        );
      }
      entries = LmsStore.instance.scheduleVisibleToStudent(cy);
    }

    entries = [...entries]..sort((a, b) => a.dayLabel.compareTo(b.dayLabel));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      floatingActionButton: widget.isInstructor
          ? FloatingActionButton(
              onPressed: () => _addSlot(context, user.id, primary),
              backgroundColor: primary,
              child: const Icon(Icons.add),
            )
          : null,
      body: entries.isEmpty
          ? Center(
              child: Text(
                widget.isInstructor
                    ? 'Add class times for your subjects.'
                    : 'No schedule published yet.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, i) {
                final e = entries[i];
                final sub = LmsStore.instance.subjectById(e.subjectId);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: primary.withOpacity(0.15),
                      child: Icon(Icons.event_note, color: primary),
                    ),
                    title: Text(e.title),
                    subtitle: Text(
                      '${e.dayLabel} · ${e.startTime} – ${e.endTime}'
                      '${sub != null ? '\n${sub.title}' : ''}',
                    ),
                    trailing: widget.isInstructor
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              await LmsStore.instance.deleteScheduleEntry(e.id);
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }

  Future<void> _addSlot(BuildContext context, String doctorId, Color primary) async {
    final subjects = LmsStore.instance.subjectsForDoctor(doctorId);
    if (subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a subject first.')),
      );
      return;
    }

    Subject? selected = subjects.first;
    String day = _days.first;
    final titleCtrl = TextEditingController(text: selected.title);
    final startCtrl = TextEditingController(text: '09:00');
    final endCtrl = TextEditingController(text: '10:30');

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return AlertDialog(
              title: const Text('Add class slot'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<Subject>(
                      value: selected,
                      items: subjects
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.title),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        setModal(() {
                          selected = v;
                          titleCtrl.text = v!.title;
                        });
                      },
                    ),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Label on timetable'),
                    ),
                    DropdownButtonFormField<String>(
                      value: day,
                      items: _days.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (v) => setModal(() => day = v ?? day),
                    ),
                    TextField(
                      controller: startCtrl,
                      decoration: const InputDecoration(labelText: 'Start (e.g. 09:00)'),
                    ),
                    TextField(
                      controller: endCtrl,
                      decoration: const InputDecoration(labelText: 'End (e.g. 10:30)'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                FilledButton(
                  onPressed: () async {
                    if (selected == null) return;
                    await LmsStore.instance.addScheduleEntry(
                      doctorId: doctorId,
                      subjectId: selected!.id,
                      title: titleCtrl.text.trim().isEmpty ? selected!.title : titleCtrl.text.trim(),
                      dayLabel: day,
                      startTime: startCtrl.text.trim(),
                      endTime: endCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    setState(() {});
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
    startCtrl.dispose();
    endCtrl.dispose();
  }
}
