import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/password_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get passwordCollection =>
      _firestore.collection('users').doc(uid).collection('passwords');

  // Save Password
  Future<void> addPassword(PasswordModel password) async {
    await passwordCollection.add(password.toMap());
  }

  // Get Passwords
  Stream<List<PasswordModel>> getPasswords() {
    print("Current UID: $uid");
    return passwordCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print("Documents found: ${snapshot.docs.length}");
          return snapshot.docs.map((doc) {
            print(doc.data());
            return PasswordModel.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  // Delete Password
  Future<void> deletePassword(String id) async {
    await passwordCollection.doc(id).delete();
  }

  // Update Password
  Future<void> updatePassword(PasswordModel password) async {
    await passwordCollection.doc(password.id).update(password.toMap());
  }
}
