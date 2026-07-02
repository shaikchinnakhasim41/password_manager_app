import 'package:cloud_firestore/cloud_firestore.dart';

class PasswordModel {
  final String id;
  final String title;
  final String username;
  final String password;
  final String website;
  final String notes;
  final DateTime createdAt;

  PasswordModel({
    required this.id,
    required this.title,
    required this.username,
    required this.password,
    required this.website,
    required this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "username": username,
      "password": password,
      "website": website,
      "notes": notes,
      "createdAt": createdAt,
    };
  }

  factory PasswordModel.fromMap(String id, Map<String, dynamic> map) {
    return PasswordModel(
      id: id,
      title: map["title"] ?? "",
      username: map["username"] ?? "",
      password: map["password"] ?? "",
      website: map["website"] ?? "",
      notes: map["notes"] ?? "",
      createdAt: (map["createdAt"] as Timestamp).toDate(),
    );
  }
}
