import 'package:flutter/material.dart';
import 'package:get/get.dart';
// تأكد من استيراد الملف الذي يحتوي على StudentIDCard إذا كان في ملف منفصل
// import 'package:cares_lms_new/views/Student/student_dashboard.dart'; 

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Student Profile", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.settings_outlined)),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- 1. Profile Header ---
            _buildProfileHeader(),

            const SizedBox(height: 30),

            // --- 2. Quick Stats ---
            _buildQuickStats(),

            const SizedBox(height: 30),

            // --- 3. Settings Menu ---
            _buildProfileMenu(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              const CircleAvatar(
                radius: 60,
                backgroundColor: Colors.indigo,
                child: Icon(Icons.person, size: 70, color: Colors.white),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                  child: const Icon(Icons.edit, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            "Momen Magdy", 
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Text(
            "ID: 202610589", 
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStatCard("Enrolled", "8", Colors.blue),
          _buildStatCard("Completed", "3", Colors.green),
          _buildStatCard("Certificates", "2", Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildProfileMenu(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          children: [
            _buildMenuItem(Icons.person_outline, "Personal Information", Colors.indigo, () {}),
            
            // --- التعديل هنا: إضافة زر الـ ID Card ---
            _buildMenuItem(
              Icons.badge_outlined, 
              "Student ID Card", 
              Colors.purple, 
              () => Get.to(() => const StudentIDCard()) // استدعاء صفحة الـ ID
            ),

            _buildMenuItem(Icons.notifications_none_rounded, "Notifications", Colors.orange, () {}),
            _buildMenuItem(Icons.security_rounded, "Change Password", Colors.green, () {}),
            _buildMenuItem(Icons.help_outline_rounded, "Support Center", Colors.blue, () {}),
            const Divider(height: 1),
            _buildMenuItem(Icons.logout_rounded, "Logout", Colors.red, () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, Color color, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}

// ---------------------------------------------------------
// ضع كلاس الـ StudentIDCard هنا أو في نهاية الملف ليعمل الزر
// ---------------------------------------------------------
class StudentIDCard extends StatelessWidget {
  const StudentIDCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student ID Card"), centerTitle: true),
      body: Center(
        child: Container(
          width: 320,
          height: 480,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
          ),
          child: Column(
            children: [
              Container(
                height: 80,
                decoration: const BoxDecoration(
                  color: Colors.indigo,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: const Center(child: Text("UNIVERSITY ID", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ),
              const SizedBox(height: 30),
              const CircleAvatar(radius: 50, backgroundColor: Colors.indigo, child: Icon(Icons.person, size: 60, color: Colors.white)),
              const SizedBox(height: 20),
              const Text("Momen Magdy", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text("Software Engineering", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),
              _idInfo("Student ID", "202610589"),
              _idInfo("Level", "Level 3"),
              const Spacer(),
              const Icon(Icons.qr_code_scanner, size: 60),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _idInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))],
      ),
    );
  }
}
