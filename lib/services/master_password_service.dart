import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MasterPasswordService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<void> createUserSecurity({
    required String name,
    required String email,
    required String masterPassword,
  }) async {
    final hash = hashPassword(masterPassword);

    final userRef = _firestore.collection('users').doc(uid);

    await userRef.set({});

    await userRef.collection('profile').doc('info').set({
      'name': name,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await userRef.collection('security').doc('vault').set({
      'masterPasswordHash': hash,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> verifyMasterPassword(String password) async {
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('security')
        .doc('vault')
        .get();

    if (!doc.exists) return false;

    final storedHash = doc['masterPasswordHash'];

    return storedHash == hashPassword(password);
  }

  Future<void> updateMasterPassword(String newPassword) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('security')
        .doc('vault')
        .update({
          'masterPasswordHash': hashPassword(newPassword),
          'lastUpdated': FieldValue.serverTimestamp(),
        });
  }
}
