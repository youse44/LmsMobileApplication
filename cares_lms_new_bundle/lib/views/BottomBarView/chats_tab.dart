import 'package:flutter/material.dart';

import 'package:cares_lms_new/services/lms_store.dart';
import 'package:cares_lms_new/views/BottomBarView/chat_detail_screen.dart';

class ChatsTab extends StatefulWidget {
  final bool isInstructor;

  const ChatsTab({super.key, required this.isInstructor});

  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  @override
  Widget build(BuildContext context) {
    final me = LmsStore.instance.currentUser;
    if (me == null) return const Scaffold(body: Center(child: Text('Not signed in')));

    final primary = widget.isInstructor ? Colors.deepOrange.shade800 : const Color(0xFF3949AB);

    if (widget.isInstructor) {
      final threads = LmsStore.instance.threadsForDoctor(me.id);
      return Scaffold(
        appBar: AppBar(title: const Text('Chats')),
        body: threads.isEmpty
            ? const Center(child: Text('No conversations yet.'))
            : ListView.builder(
                itemCount: threads.length,
                itemBuilder: (context, i) {
                  final t = threads[i];
                  final stu = LmsStore.instance.userById(t.studentId);
                  final sub = LmsStore.instance.subjectById(t.subjectId);
                  final unread = t.unreadForDoctor > 0;
                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(
                      stu?.name ?? 'Student',
                      style: TextStyle(fontWeight: unread ? FontWeight.bold : FontWeight.normal),
                    ),
                    subtitle: Text(sub?.title ?? ''),
                    trailing: unread
                        ? Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: Text(
                              '${t.unreadForDoctor}',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          )
                        : null,
                    onTap: () async {
                      await Navigator.push<void>(
                        context,
                        MaterialPageRoute(builder: (_) => ChatDetailScreen(thread: t)),
                      );
                      setState(() {});
                    },
                  );
                },
              ),
      );
    }

    final cy = me.classYear;
    if (cy == null || cy.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chats')),
        body: const Center(child: Text('Class/year missing.')),
      );
    }

    final subjects = LmsStore.instance.subjectsForStudentClass(cy);

    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: subjects.isEmpty
          ? const Center(child: Text('No subjects in your class yet.'))
          : ListView.builder(
              itemCount: subjects.length,
              itemBuilder: (context, i) {
                final s = subjects[i];
                final doc = LmsStore.instance.userById(s.doctorId);
                final thread = LmsStore.instance.findThread(me.id, s.doctorId, s.id);
                final unreadCount = thread?.unreadForStudent ?? 0;
                final unread = unreadCount > 0;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: primary.withOpacity(0.15),
                    child: Icon(Icons.school, color: primary),
                  ),
                  title: Text(
                    doc?.name ?? 'Instructor',
                    style: TextStyle(fontWeight: unread ? FontWeight.bold : FontWeight.normal),
                  ),
                  subtitle: Text(s.title),
                  trailing: unread
                      ? Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: () async {
                    final th = await LmsStore.instance.getOrCreateThread(
                      studentId: me.id,
                      doctorId: s.doctorId,
                      subjectId: s.id,
                    );
                    if (!context.mounted) return;
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute(builder: (_) => ChatDetailScreen(thread: th)),
                    );
                    setState(() {});
                  },
                );
              },
            ),
    );
  }
}
