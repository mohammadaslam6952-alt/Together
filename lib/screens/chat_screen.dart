import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {
  final String peerId; final String peerName;
  const ChatScreen({super.key, required this.peerId, required this.peerName});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}
class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController(); bool sending = false;
  String get chatId { final ids = [FirebaseAuth.instance.currentUser!.uid, widget.peerId]..sort(); return ids.join('_'); }
  CollectionReference<Map<String, dynamic>> get messages => FirebaseFirestore.instance.collection('chats').doc(chatId).collection('messages');
  Future<void> send() async {
    final text = input.text.trim(); if (text.isEmpty || sending) return;
    setState(() => sending = true); input.clear();
    try {
      final me = FirebaseAuth.instance.currentUser!;
      await FirebaseFirestore.instance.collection('chats').doc(chatId).set({'members': [me.uid, widget.peerId], 'lastMessage': text, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      await messages.add({'text': text, 'senderId': me.uid, 'createdAt': FieldValue.serverTimestamp(), 'type': 'text'});
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message could not be sent. Check your connection.'))); }
    if (mounted) setState(() => sending = false);
  }
  @override
  void dispose() { input.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final myId = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(appBar: AppBar(title: Row(children: [CircleAvatar(radius: 18, child: Text(widget.peerName.isNotEmpty ? widget.peerName[0].toUpperCase() : '?')), const SizedBox(width: 10), Expanded(child: Text(widget.peerName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)))])),
      body: Column(children: [Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: messages.orderBy('createdAt').snapshots(), builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('Unable to load messages.'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text('Say hello and start the conversation 👋'));
        return ListView.builder(reverse: false, padding: const EdgeInsets.all(16), itemCount: docs.length, itemBuilder: (context, index) {
          final data = docs[index].data(); final mine = data['senderId'] == myId; final timestamp = data['createdAt'] as Timestamp?;
          return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: Container(constraints: const BoxConstraints(maxWidth: 290), margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: mine ? const Color(0xFF173B59) : Colors.white, borderRadius: BorderRadius.circular(17)), child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Align(alignment: Alignment.centerLeft, child: Text((data['text'] ?? '').toString(), style: TextStyle(color: mine ? Colors.white : const Color(0xFF14283F), fontSize: 15))), if (timestamp != null) Text(DateFormat('h:mm a').format(timestamp.toDate()), style: TextStyle(color: mine ? Colors.white70 : Colors.black45, fontSize: 10))])));
        });
      })), SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), child: Row(children: [Expanded(child: TextField(controller: input, minLines: 1, maxLines: 4, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(hintText: 'Write a message...', contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)))), const SizedBox(width: 8), IconButton.filled(onPressed: sending ? null : send, style: IconButton.styleFrom(backgroundColor: const Color(0xFF173B59), foregroundColor: Colors.white), icon: const Icon(Icons.send_rounded))])))]),
    );
  }
}
