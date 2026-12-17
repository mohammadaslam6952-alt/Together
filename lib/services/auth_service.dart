import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String name, String email, String password) async {
    if (name.isEmpty) throw FirebaseAuthException(code: 'invalid-name', message: 'Please enter your name.');
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await credential.user!.updateDisplayName(name);
    await _db.collection('users').doc(credential.user!.uid).set({
      'uid': credential.user!.uid, 'name': name, 'email': email,
      'photoUrl': '', 'createdAt': FieldValue.serverTimestamp(), 'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  Future<void> signOut() => _auth.signOut();
}
