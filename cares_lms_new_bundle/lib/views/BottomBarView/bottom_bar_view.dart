import 'package:flutter/material.dart';

import 'package:cares_lms_new/views/BottomBarView/chats_tab.dart';
import 'package:cares_lms_new/views/BottomBarView/courses_tab.dart';
import 'package:cares_lms_new/views/BottomBarView/profile_tab.dart';
import 'package:cares_lms_new/views/BottomBarView/schedule_tab.dart';

class BottomBarView extends StatefulWidget {
  final bool isInstructor;

  const BottomBarView({super.key, this.isInstructor = false});

  @override
  State<BottomBarView> createState() => _BottomBarViewState();
}

class _BottomBarViewState extends State<BottomBarView> {
  int _index = 1;

  @override
  Widget build(BuildContext context) {
    final accent = widget.isInstructor ? Colors.deepOrange.shade800 : const Color(0xFF3949AB);

    final pages = [
      ScheduleTab(isInstructor: widget.isInstructor),
      CoursesTab(isInstructor: widget.isInstructor),
      ChatsTab(isInstructor: widget.isInstructor),
      ProfileTab(isInstructor: widget.isInstructor),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: accent,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today_outlined), label: 'Schedule'),
          BottomNavigationBarItem(icon: Icon(Icons.auto_stories_outlined), label: 'Courses'),
          BottomNavigationBarItem(icon: Icon(Icons.forum_outlined), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
