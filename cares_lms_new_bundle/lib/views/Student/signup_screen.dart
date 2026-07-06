import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3F51B5),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            const Text("Create Account", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 40),
            _buildInput("Full Name", Icons.person_outline),
            const SizedBox(height: 15),
            _buildInput("Student ID", Icons.badge_outlined),
            const SizedBox(height: 15),
            _buildInput("Email", Icons.email_outlined),
            const SizedBox(height: 15),
            _buildInput("Password", Icons.lock_outline, isPass: true),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, fixedSize: const Size(200, 50), shape: const StadiumBorder()),
              onPressed: () => Get.back(),
              child: const Text("SIGN UP", style: TextStyle(color: Color(0xFF3F51B5), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(String hint, IconData icon, {bool isPass = false}) {
    return TextField(
      obscureText: isPass,
      decoration: InputDecoration(
        hintText: hint, filled: true, fillColor: Colors.white,
        prefixIcon: Icon(icon, color: Colors.indigo),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
      ),
    );
  }
}
