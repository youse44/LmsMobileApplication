import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:cares_lms_new/services/lms_store.dart';
import 'package:cares_lms_new/views/Authentication/LoginScreen/login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _isDoctor = false;
  final _name = TextEditingController();
  final _studentId = TextEditingController();
  final _classYear = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _studentId.dispose();
    _classYear.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_pass.text.length < 8) {
      Get.snackbar('Invalid password', 'Use at least 8 characters.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_pass.text != _confirm.text) {
      Get.snackbar('Mismatch', 'Passwords do not match.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty) {
      Get.snackbar('Missing fields', 'Fill name and email.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (!_isDoctor) {
      if (_studentId.text.trim().isEmpty || _classYear.text.trim().isEmpty) {
        Get.snackbar(
            'Missing fields', 'Student ID and class/year are required.',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }
    }

    setState(() => _busy = true);
    await LmsStore.instance.load();

    if (LmsStore.instance.emailExists(_email.text)) {
      setState(() => _busy = false);
      Get.snackbar('Email in use', 'Sign in or use another email.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    print(
        'Registering user: ${_email.text}, role: ${_isDoctor ? 'doctor' : 'student'}');

    if (_isDoctor) {
      await LmsStore.instance.registerDoctor(
        name: _name.text,
        email: _email.text,
        password: _pass.text,
      );
    } else {
      await LmsStore.instance.registerStudent(
        name: _name.text,
        studentId: _studentId.text,
        email: _email.text,
        password: _pass.text,
        classYear: _classYear.text,
      );
    }

    setState(() => _busy = false);
    if (!mounted) return;
    Get.snackbar('Success', 'Account created. Please sign in.',
        backgroundColor: Colors.green.shade700, colorText: Colors.white);
    Get.offAll(() => const LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    final accent =
        _isDoctor ? Colors.deepOrange.shade800 : const Color(0xFF3949AB);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create account'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isDoctor ? 'Instructor registration' : 'Student registration',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('All fields must be in English.',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text('Student'),
                Switch(
                    value: _isDoctor,
                    onChanged: (v) => setState(() => _isDoctor = v)),
                const Text('Instructor'),
              ],
            ),
            const SizedBox(height: 12),
            _labeledField('Full name', _name, Icons.person_outline),
            if (!_isDoctor) ...[
              const SizedBox(height: 12),
              _labeledField('Student ID', _studentId, Icons.badge_outlined),
              const SizedBox(height: 12),
              _labeledField('Class / year (e.g. Year 3)', _classYear,
                  Icons.groups_outlined),
            ],
            const SizedBox(height: 12),
            _labeledField('Email', _email, Icons.email_outlined,
                keyboard: TextInputType.emailAddress),
            const SizedBox(height: 12),
            _labeledField('Password (min 8)', _pass, Icons.lock_outline,
                obscure: true),
            const SizedBox(height: 12),
            _labeledField('Confirm password', _confirm, Icons.lock_reset,
                obscure: true),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _busy
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Register', style: TextStyle(fontSize: 17)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _labeledField(
    String label,
    TextEditingController c,
    IconData icon, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          obscureText: obscure,
          keyboardType: keyboard,
          decoration: InputDecoration(
            prefixIcon: Icon(icon),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
      ],
    );
  }
}
