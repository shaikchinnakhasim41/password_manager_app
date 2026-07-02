import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/firestore_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  final FirestoreService firestoreService = FirestoreService();

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(radius: 45, child: Icon(Icons.person, size: 50)),

            const SizedBox(height: 20),

            Text(
              user?.email ?? "No Email",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Chip(
              avatar: Icon(
                user?.emailVerified == true ? Icons.verified : Icons.error,
                color: Colors.white,
              ),
              backgroundColor: user?.emailVerified == true
                  ? Colors.green
                  : Colors.red,
              label: Text(
                user?.emailVerified == true
                    ? "Email Verified"
                    : "Email Not Verified",
                style: const TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 30),

            Card(
              elevation: 4,
              child: ListTile(
                leading: const Icon(Icons.lock),
                title: const Text("Saved Passwords"),
                trailing: StreamBuilder(
                  stream: firestoreService.getPasswords(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    final passwords = snapshot.data!;

                    return CircleAvatar(
                      child: Text(passwords.length.toString()),
                    );
                  },
                ),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: logout,
                icon: const Icon(Icons.logout),
                label: const Text("Logout"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
