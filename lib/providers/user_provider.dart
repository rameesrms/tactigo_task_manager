import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class UserProvider extends ChangeNotifier {
  Stream<List<UserProfile>> searchUsers(String query) {
    if (query.trim().isEmpty) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection("users")
        .where("usernameLower",
            isGreaterThanOrEqualTo: query.toLowerCase(),
            isLessThanOrEqualTo: "${query.toLowerCase()}\uf8ff")
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => UserProfile.fromMap(d.id, d.data()))
            .toList());
  }

  Stream<List<UserProfile>> getAllUsers() {
    return FirebaseFirestore.instance
        .collection("users")
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => UserProfile.fromMap(d.id, d.data()))
            .toList());
  }
}
