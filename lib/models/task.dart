import 'package:cloud_firestore/cloud_firestore.dart';

class AssignedUser {
  final String uid;
  final String username;

  AssignedUser({required this.uid, required this.username});

  Map<String, dynamic> toMap() => {'uid': uid, 'username': username};

  factory AssignedUser.fromMap(Map<String, dynamic> map) =>
      AssignedUser(uid: map['uid'], username: map['username']);
}

class Task {
  String id;
  String title;
  String description;
  DateTime dueAt;
  bool isCompleted;
  String createdBy;
  String createdByName;
  List<String> assignedToUids;
  List<AssignedUser> assignedTo;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueAt,
    required this.isCompleted,
    required this.createdBy,
    required this.createdByName,
    required this.assignedToUids,
    required this.assignedTo,
  });

  Map<String, dynamic> toMap() => {
        "title": title,
        "description": description,
        "dueAt": dueAt,
        "isCompleted": isCompleted,
        "createdBy": createdBy,
        "createdByName": createdByName,
        "assignedToUids": assignedToUids,
        "assignedTo": assignedTo.map((u) => u.toMap()).toList(),
      };

  factory Task.fromMap(String id, Map<String, dynamic> map) => Task(
        id: id,
        title: map["title"],
        description: map["description"],
        dueAt: (map["dueAt"] as Timestamp).toDate(),
        isCompleted: map["isCompleted"],
        createdBy: map["createdBy"],
        createdByName: map["createdByName"],
        assignedToUids: List<String>.from(map["assignedToUids"] ?? []),
        assignedTo: (map["assignedTo"] as List)
            .map((e) => AssignedUser.fromMap(e))
            .toList(),
      );
}
