import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExamsPage extends StatelessWidget {
  const ExamsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      appBar: AppBar(
        title: const Text("Exams & Results", 
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF3F51B5), // نفس لون مشروعك (الأزرق)
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // --- قسم الامتحانات القادمة ---
          const Row(
            children: [
              Icon(Icons.upcoming, color: Colors.orange),
              SizedBox(width: 10),
              Text("Upcoming Exams", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 15),
          
          _buildExamCard("Logic Design Midterm", "Monday, 10 Oct", "09:00 AM", Colors.orange),
          _buildExamCard("Mobile Programming Quiz", "Wednesday, 12 Oct", "11:00 AM", Colors.blue),
          
          const SizedBox(height: 30),
          
          // --- قسم النتائج الأخيرة ---
          const Row(
            children: [
              Icon(Icons.grade, color: Colors.green),
              SizedBox(width: 10),
              Text("Latest Results", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          
          _buildResultTile("C++ Programming", "A+", Colors.green),
          _buildResultTile("Embedded Systems", "B", Colors.blue),
          _buildResultTile("Microprocessors", "A-", Colors.indigo),
          
          const SizedBox(height: 20),
          
          // زرار لتحميل بيان درجات كامل (PDF)
          ElevatedButton.icon(
            onPressed: () => Get.snackbar("Download", "Downloading Transcript PDF..."),
            icon: const Icon(Icons.download),
            label: const Text("Download Full Transcript"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F51B5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
          )
        ],
      ),
    );
  }

  // ويدجت كارت الامتحان
  Widget _buildExamCard(String title, String date, String time, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 2,
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(Icons.edit_document, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("$date | $time"),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      ),
    );
  }

  // ويدجت نتيجة المادة
  Widget _buildResultTile(String subject, String grade, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 5))
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(subject, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(grade, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }
}
