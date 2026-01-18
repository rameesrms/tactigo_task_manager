import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  User? user;
  String? username; // loaded from Firestore

  AuthProvider() {
    _auth.authStateChanges().listen((u) async {
      user = u;
      if (u != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(u.uid)
            .get();
        username = doc.data()?['username'];
      } else {
        username = null;
      }
      notifyListeners();
    });
  }

  Future<void> login(String email, String pass) async {
    await _auth.signInWithEmailAndPassword(email: email, password: pass);
  }

  Future<void> register(String email, String pass, String username) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: pass,
    );

    await FirebaseFirestore.instance
        .collection('users')
        .doc(cred.user!.uid)
        .set({
      'email': email,
      'username': username,
      'usernameLower': username.toLowerCase(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
