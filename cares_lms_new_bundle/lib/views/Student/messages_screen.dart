import 'package:flutter/material.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: ListView.separated(
        padding: const EdgeInsets.all(15),
        itemCount: 3, // عدد المحادثات
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.indigo,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text("Instructor ${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text("Hello Momen, how can I help you with the lesson?"),
            trailing: const Text("12:30 PM", style: TextStyle(fontSize: 12, color: Colors.grey)),
            onTap: () {
              // نبرمج الشات لاحقاً
            },
          );
        },
      ),
    );
  }
}
