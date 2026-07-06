import 'package:flutter/material.dart';

import 'package:cares_lms_new/models/lms_models.dart';
import 'package:cares_lms_new/services/lms_store.dart';

class ChatDetailScreen extends StatefulWidget {
  final ChatThread thread;

  const ChatDetailScreen({super.key, required this.thread});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final me = LmsStore.instance.currentUser;
      if (me == null) return;
      if (me.isDoctor) {
        await LmsStore.instance.markThreadReadForDoctor(widget.thread.id);
      } else {
        await LmsStore.instance.markThreadReadForStudent(widget.thread.id);
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = LmsStore.instance.currentUser;
    if (me == null) return const Scaffold(body: Center(child: Text('Not signed in')));

    final subject = LmsStore.instance.subjectById(widget.thread.subjectId);
    final messages = LmsStore.instance.messagesForThread(widget.thread.id);
    final primary = me.isDoctor ? Colors.deepOrange.shade800 : const Color(0xFF3949AB);

    return Scaffold(
      appBar: AppBar(
        title: Text(subject?.title ?? 'Chat'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, i) {
                final m = messages[i];
                final mine = m.senderId == me.id;
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: mine ? primary.withOpacity(0.9) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(color: mine ? Colors.white : Colors.black87),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      decoration: InputDecoration(
                        hintText: 'Message…',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      minLines: 1,
                      maxLines: 4,
                    ),
                  ),
                  IconButton.filled(
                    onPressed: () async {
                      final t = _text.text.trim();
                      if (t.isEmpty) return;
                      await LmsStore.instance.sendMessage(
                        thread: widget.thread,
                        senderId: me.id,
                        text: t,
                        senderIsDoctor: me.isDoctor,
                      );
                      _text.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
