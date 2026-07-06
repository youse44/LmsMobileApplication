import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';

// --- 1️⃣ شاشة الـ Bottom Navigation Bar (التي كانت تظهر باللون الأحمر) ---
class BottomBarView extends StatefulWidget {
  const BottomBarView({super.key});

  @override
  State<BottomBarView> createState() => _BottomBarViewState();
}

class _BottomBarViewState extends State<BottomBarView> {
  int _index = 1; // يبدأ على صفحة الكورسات

  final List<Widget> _pages = [
    const SchedulePage(),
    const CoursesPage(),
    const ExamsPage(),
    const MessagesPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (val) => setState(() => _index = val),
        selectedItemColor: const Color(0xFF3F51B5),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined), label: "Schedule"),
          BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_rounded), label: "Courses"),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined), label: "Exams"),
          BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline), label: "Messages"),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: "Profile"),
        ],
      ),
    );
  }
}

// --- 2️⃣ صفحة الكورسات ---
class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});
  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  final List<Map<String, dynamic>> allCourses = [
    {
      "name": "C++ Programming",
      "doc": "Dr. Mohamed Abd El-Fattah",
      "icon": Icons.code,
      "color": Colors.blue,
      "pdf": "https://www.africau.edu/images/default/sample.pdf"
    },
    {
      "name": "Logic Design",
      "doc": "Dr. Haymen Hassan",
      "icon": Icons.account_tree,
      "color": Colors.teal,
      "pdf": "https://www.africau.edu/images/default/sample.pdf"
    },
    {
      "name": "Mobile Apps",
      "doc": "Dr. Dina Abdel-Hafiz",
      "icon": Icons.smartphone,
      "color": Colors.green,
      "pdf": "https://www.africau.edu/images/default/sample.pdf"
    },
  ];

  Future<void> _openPdf(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar("Error", "Could not open PDF",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("My Courses",
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15),
        itemCount: allCourses.length,
        itemBuilder: (context, i) => InkWell(
          onTap: () => _openPdf(allCourses[i]['pdf']),
          child: Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(allCourses[i]['icon'],
                    color: allCourses[i]['color'], size: 40),
                const SizedBox(height: 10),
                Text(allCourses[i]['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(allCourses[i]['doc'],
                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- 3️⃣ صفحة الرسائل (المصلحة) ---
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text("Messages"), backgroundColor: Colors.indigo),
      body: ListView(
        children: [
          _buildChatTile("Dr. Mohamed Abd El-Fattah",
              "The lecture PDF is uploaded.", "2m ago", true),
          _buildChatTile("Dr. Dina Abdel-Hafiz", "Don't forget the assignment.",
              "1h ago", false),
        ],
      ),
    );
  }

  Widget _buildChatTile(String name, String msg, String time, bool isUnread) {
    return ListTile(
      leading: const CircleAvatar(
          backgroundColor: Colors.indigo,
          child: Icon(Icons.person, color: Colors.white)),
      title: Text(name,
          style: TextStyle(
              fontWeight: isUnread ? FontWeight.bold : FontWeight.normal)),
      subtitle: Text(msg),
      trailing: Text(time, style: const TextStyle(fontSize: 12)),
    );
  }
}

// --- 4️⃣ صفحة الامتحانات ---
class ExamsPage extends StatefulWidget {
  const ExamsPage({super.key});

  @override
  State<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends State<ExamsPage> {
  Future<void> _pickAndSubmitAssignment() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null) {
      PlatformFile file = result.files.first;
      // Here you would typically upload the file to your server
      // For now, just show a success message
      Get.snackbar(
        "Assignment Submitted",
        "File: ${file.name} selected successfully!",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        "No File Selected",
        "Please select a file to submit.",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text("Exams"), backgroundColor: Colors.indigo),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Midterm starts on Oct 25th"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _pickAndSubmitAssignment,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
              child: const Text("Submit Assignment",
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 5️⃣ صفحة الجدول ---
class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Schedule")),
      body: const ListTile(
          leading: Icon(Icons.event),
          title: Text("Sunday: Logic Design"),
          subtitle: Text("10:00 AM")),
    );
  }
}

// --- 6️⃣ صفحة البروفايل ---
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => Get.offAllNamed('/login'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text("LOGOUT", style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
