import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
   String? uid;
  TaskProvider(this.uid);

  void updateUid(String? newUid) {
    uid = newUid;
    notifyListeners(); // important!
  }

   Stream<List<Task>> taskStream() {
     print("TaskProvider.uid = $uid");

     if (uid == null) {
       print("uid is null so returning empty stream");
       return const Stream.empty();
     }

     return FirebaseFirestore.instance
         .collection('tasks')
         .where('assignedToUids', arrayContains: uid)
         .orderBy('dueAt')
         .snapshots()
         .map((snap) {
       // Debug logging
       print("Firestore raw docs count = ${snap.docs.length}");
       for (var d in snap.docs) {
         print("Raw Firestore data: ${d.data()}");
       }

       final tasks = snap.docs
           .map((d) => Task.fromMap(d.id, d.data()))
           .toList();

       print("Converted task list length = ${tasks.length}");
       return tasks;
     });
   }

  Future<void> addTask(Task task) async {
    await FirebaseFirestore.instance.collection('tasks').add(task.toMap());
  }

  Future<void> toggleComplete(String id, bool value) async {
    await FirebaseFirestore.instance
        .collection('tasks')
        .doc(id)
        .update({'isCompleted': value});
  }
}
