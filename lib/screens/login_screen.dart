import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  bool obscure = true;
  String? error;

  Future<void> login() async {
    setState(() { busy = true; error = null; });
    try { await AuthService().signIn(email.text.trim(), password.text); }
    on FirebaseAuthException catch (e) { setState(() => error = e.message ?? 'Login failed.'); }
    catch (_) { setState(() => error = 'Something went wrong. Please try again.'); }
    if (mounted) setState(() => busy = false);
  }

  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: SingleChildScrollView(
      padding: const EdgeInsets.all(28), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 28),
        Container(width: 76, height: 76, decoration: BoxDecoration(color: const Color(0xFF173B59), borderRadius: BorderRadius.circular(24)), child: const Icon(Icons.forum_rounded, color: Colors.white, size: 38)),
        const SizedBox(height: 24),
        const Text('Welcome back', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFF14283F))),
        const SizedBox(height: 8), const Text('Sign in and pick up where you left off.', style: TextStyle(color: Color(0xFF718096))),
        const SizedBox(height: 32),
        const Text('Email address'), const SizedBox(height: 8), TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'you@example.com', prefixIcon: Icon(Icons.mail_outline))),
        const SizedBox(height: 18), const Text('Password'), const SizedBox(height: 8), TextField(controller: password, obscureText: obscure, decoration: InputDecoration(hintText: 'Enter your password', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)))),
        if (error != null) ...[const SizedBox(height: 12), Text(error!, style: const TextStyle(color: Colors.red))],
        const SizedBox(height: 24), FilledButton(onPressed: busy ? null : login, style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 17), backgroundColor: const Color(0xFF173B59)), child: busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Sign in')),
        const SizedBox(height: 18), Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text("New to Together? "), TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())), child: const Text('Create account'))]),
      ]),
    ))),
  );
}
