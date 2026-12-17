import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'chat_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(title: const Text('Together', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24)), actions: [IconButton(tooltip: 'Sign out', onPressed: () => AuthService().signOut(), icon: const Icon(Icons.logout))]),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 16), child: Text('Hello, ${me.displayName ?? 'there'} 👋', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('PEOPLE', style: TextStyle(letterSpacing: 1.3, fontWeight: FontWeight.w700, color: Color(0xFF718096), fontSize: 12))),
        const SizedBox(height: 8), Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('users').orderBy('name').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return const Center(child: Text('Could not load users. Check Firestore setup and rules.'));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final users = snapshot.data!.docs.where((d) => d.id != me.uid).toList();
            if (users.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(28), child: Text('No other members yet. Ask a friend to create a Together account.')));
            return ListView.separated(padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: users.length, separatorBuilder: (_, __) => const Divider(height: 1, indent: 72), itemBuilder: (context, index) {
              final data = users[index].data(); final name = (data['name'] ?? 'Together user').toString();
              return ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4), leading: CircleAvatar(backgroundColor: const Color(0xFFDCEAF3), child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(color: Color(0xFF173B59), fontWeight: FontWeight.bold))), title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: const Text('Tap to start chatting'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peerId: users[index].id, peerName: name))));
            });
          },
        )),
      ]),
    );
  }
}
