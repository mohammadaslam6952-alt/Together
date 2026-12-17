import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}
class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController(); final email = TextEditingController(); final password = TextEditingController();
  bool busy = false; String? error;
  Future<void> createAccount() async {
    setState(() { busy = true; error = null; });
    try { await AuthService().register(name.text.trim(), email.text.trim(), password.text); if (mounted) Navigator.pop(context); }
    on FirebaseAuthException catch (e) { setState(() => error = e.message ?? 'Registration failed.'); }
    catch (_) { setState(() => error = 'Something went wrong. Please try again.'); }
    if (mounted) setState(() => busy = false);
  }
  @override
  void dispose() { name.dispose(); email.dispose(); password.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Create account')), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: ListView(padding: const EdgeInsets.all(24), children: [
    const SizedBox(height: 20), const Text('Join Together', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800)), const SizedBox(height: 8), const Text('Create your account to start connecting.'), const SizedBox(height: 28),
    const Text('Your name'), const SizedBox(height: 8), TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(hintText: 'Your name', prefixIcon: Icon(Icons.person_outline))), const SizedBox(height: 16),
    const Text('Email address'), const SizedBox(height: 8), TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'you@example.com', prefixIcon: Icon(Icons.mail_outline))), const SizedBox(height: 16),
    const Text('Password (at least 6 characters)'), const SizedBox(height: 8), TextField(controller: password, obscureText: true, decoration: const InputDecoration(hintText: 'Create a password', prefixIcon: Icon(Icons.lock_outline))),
    if (error != null) ...[const SizedBox(height: 12), Text(error!, style: const TextStyle(color: Colors.red))], const SizedBox(height: 24), FilledButton(onPressed: busy ? null : createAccount, style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 17), backgroundColor: const Color(0xFF173B59)), child: busy ? const CircularProgressIndicator(color: Colors.white) : const Text('Create account')),
  ]))));
}
