import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';

void main() {
  runApp(const GetMaterialApp(
    home: LoginScreen(),
    debugShowCheckedModeBanner: false,
  ));
}

// ---------------------------------------------------------
// 1. شاشة تسجيل الدخول المحدثة (Login)
// ---------------------------------------------------------
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A237E),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Happy Study",
                style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 40),
            TextField(
                decoration: InputDecoration(
                    hintText: "University ID",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15)))),
            const SizedBox(height: 15),
            TextField(
                obscureText: true,
                decoration: InputDecoration(
                    hintText: "Password",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15)))),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  fixedSize: const Size(250, 50)),
              onPressed: () => Get.offAll(() => const StudentDashboard()),
              child: const Text("LOGIN",
                  style: TextStyle(
                      color: Color(0xFF1A237E), fontWeight: FontWeight.bold)),
            ),
            TextButton(
                onPressed: () => Get.to(() => const SignUpScreen()),
                child: const Text("Create New Account",
                    style: TextStyle(color: Colors.white70))),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 2. شاشة إنشاء الحساب (SignUp)
// ---------------------------------------------------------
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign Up")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const TextField(
                decoration: InputDecoration(labelText: "Full Name")),
            const TextField(decoration: InputDecoration(labelText: "Email")),
            const TextField(
                decoration: InputDecoration(labelText: "Create Password")),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: () => Get.back(), child: const Text("Register Now")),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// 3. الـ Dashboard المطور (6 أزرار سفلية شغالة)
// ---------------------------------------------------------
class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});
  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    const HomeScreen(),
    const CoursesPage(),
    const ExamsPage(),
    const TasksPage(),
    const MessagesPage(),
    const ProfilePage()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.indigo[900],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Courses"),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: "Exams"),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: "Tasks"),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chat"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// 4. TASKS PAGE (تنبيهات باللون الأحمر)
// ---------------------------------------------------------
class TasksPage extends StatelessWidget {
  const TasksPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Academic Tasks")),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          _taskItem("C++ Assignment 1", "Submit by Friday", Colors.red),
          _taskItem("Logic Lab Report", "In Progress", Colors.orange),
          _taskItem("Database Project ERD", "Pending", Colors.redAccent),
        ],
      ),
    );
  }

  Widget _taskItem(String title, String status, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(Icons.warning_amber_rounded,
            color: color), // أيقونة تحذير حمراء
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(status,
            style: TextStyle(color: color, fontWeight: FontWeight.w500)),
        trailing: Checkbox(value: false, onChanged: (v) {}),
      ),
    );
  }
}

// ---------------------------------------------------------
// 5. EXAMS PAGE (مواعيد الامتحانات)
// ---------------------------------------------------------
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
      appBar: AppBar(title: const Text("Exam Schedule")),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(15),
              children: const [
                ListTile(
                    leading: Icon(Icons.event_available, color: Colors.red),
                    title: Text("C++ Midterm"),
                    subtitle: Text("March 25 - Hall 4")),
                ListTile(
                    leading: Icon(Icons.event_available, color: Colors.red),
                    title: Text("Logic Design Quiz"),
                    subtitle: Text("March 28 - Lab 1")),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: ElevatedButton(
              onPressed: _pickAndSubmitAssignment,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Submit Assignment", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}


// ---------------------------------------------------------
// 6. PROFILE & SETTINGS (تفعيل الإعدادات)
// ---------------------------------------------------------
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 70),
        const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
        const Text("Momen Magdy",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Divider(),
        ListTile(
            leading: const Icon(Icons.settings),
            title: const Text("Settings"),
            onTap: () => Get.to(() => const SettingsScreen())),
        ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout"),
            onTap: () => Get.offAll(() => const LoginScreen())),
      ],
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        children: [
          ListTile(
              leading: const Icon(Icons.lock_reset),
              title: const Text("Change Password"),
              onTap: () {}),
          ListTile(
              leading: const Icon(Icons.language),
              title: const Text("App Language"),
              onTap: () {}),
          const SwitchListTile(
              title: Text("Dark Mode"), value: false, onChanged: null),
        ],
      ),
    );
  }
}

// أضف هنا HomeScreen و CoursesPage و MessagesPage من الكود السابق لإكمال الملف
// ---------------------------------------------------------
// Home Screen with Welcome and Quick Stats
// ---------------------------------------------------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Welcome back, Momen!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _quickStat("Courses", "5", Colors.blue),
                const SizedBox(width: 15),
                _quickStat("Assignments", "3", Colors.orange),
                const SizedBox(width: 15),
                _quickStat("Exams", "2", Colors.red),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              "Upcoming Events",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event, color: Colors.red),
                title: const Text("C++ Midterm"),
                subtitle: const Text("March 25, 10:00 AM"),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.assignment, color: Colors.orange),
                title: const Text("Logic Assignment Due"),
                subtitle: const Text("March 28"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickStat(String title, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  final List<Map<String, dynamic>> allCourses = [
    {"name": "C++ Programming", "doc": "Dr. Mohamed Abd El-Fattah", "icon": Icons.code, "color": Colors.blue, "pdf": "https://www.africau.edu/images/default/sample.pdf"},
    {"name": "Logic Design", "doc": "Dr. Haymen Hassan", "icon": Icons.account_tree, "color": Colors.teal, "pdf": "https://www.africau.edu/images/default/sample.pdf"},
    {"name": "Mobile Apps", "doc": "Dr. Dina Abdel-Hafiz", "icon": Icons.smartphone, "color": Colors.green, "pdf": "https://www.africau.edu/images/default/sample.pdf"},
  ];

  Future<void> _openPdf(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar("Error", "Could not open PDF", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Courses", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), backgroundColor: Colors.transparent, elevation: 0),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15),
        itemCount: allCourses.length,
        itemBuilder: (context, i) => InkWell(
          onTap: () => _openPdf(allCourses[i]['pdf']),
          child: Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(allCourses[i]['icon'], color: allCourses[i]['color'], size: 40),
                const SizedBox(height: 10),
                Text(allCourses[i]['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(allCourses[i]['doc'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Messages"), backgroundColor: Colors.indigo),
      body: ListView(
        children: [
          _buildChatTile("Dr. Mohamed Abd El-Fattah", "The lecture PDF is uploaded.", "2m ago", true),
          _buildChatTile("Dr. Dina Abdel-Hafiz", "Don't forget the assignment.", "1h ago", false),
        ],
      ),
    );
  }

  Widget _buildChatTile(String name, String msg, String time, bool isUnread) {
    return ListTile(
      leading: const CircleAvatar(backgroundColor: Colors.indigo, child: Icon(Icons.person, color: Colors.white)),
      title: Text(name, style: TextStyle(fontWeight: isUnread ? FontWeight.bold : FontWeight.normal)),
      subtitle: Text(msg),
      trailing: Text(time, style: const TextStyle(fontSize: 12)),
    );
  }
}
