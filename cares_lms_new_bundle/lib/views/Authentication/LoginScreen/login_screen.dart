import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:cares_lms_new/services/lms_store.dart';
import 'package:cares_lms_new/views/Authentication/RegisterScreen/register_screen.dart';
import 'package:cares_lms_new/views/BottomBarView/bottom_bar_view.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isDoctor = false;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final pass = _password.text;
    if (email.isEmpty || pass.isEmpty) {
      Get.snackbar('Missing fields', 'Enter email and password.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    setState(() => _busy = true);
    await LmsStore.instance.load();
    final role = _isDoctor ? 'doctor' : 'student';
    final user =
        await LmsStore.instance.login(email: email, password: pass, role: role);
    setState(() => _busy = false);
    if (!mounted) return;
    if (user == null) {
      print('Login failed for $email, role $role');
      Get.snackbar(
        'Login failed',
        'Wrong email, password, or role.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }
    print('Login success for ${user.name}, role ${user.role}');
    Get.offAll(() => BottomBarView(isInstructor: user.isDoctor));
  }

  @override
  Widget build(BuildContext context) {
    final primary =
        _isDoctor ? Colors.deepOrange.shade800 : const Color(0xFF3949AB);

    return Scaffold(
      backgroundColor: primary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  _isDoctor ? 'Instructor sign in' : 'Student sign in',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Use the email and password you registered with.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                ),
                const SizedBox(height: 28),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Student',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                      Switch(
                        value: _isDoctor,
                        activeThumbColor: Colors.white,
                        inactiveThumbColor: Colors.white,
                        onChanged: (v) => setState(() => _isDoctor = v),
                      ),
                      const Text('Instructor',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _field('Email', Icons.email_outlined, _email, false, primary),
                const SizedBox(height: 14),
                _field(
                    'Password', Icons.lock_outline, _password, true, primary),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primary,
                      shape: const StadiumBorder(),
                      elevation: 4,
                    ),
                    child: _busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Log in',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => Get.to(() => const RegisterScreen()),
                  child: const Text(
                    'Create an account',
                    style: TextStyle(
                        color: Colors.white,
                        decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(String hint, IconData icon, TextEditingController c,
      bool obscure, Color iconColor) {
    return TextField(
      controller: c,
      obscureText: obscure,
      keyboardType:
          obscure ? TextInputType.visiblePassword : TextInputType.emailAddress,
      autocorrect: false,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: iconColor),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      ),
    );
  }
}
