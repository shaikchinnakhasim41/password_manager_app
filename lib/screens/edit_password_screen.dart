import 'package:flutter/material.dart';

import '../models/password_model.dart';
import '../services/firestore_service.dart';

class EditPasswordScreen extends StatefulWidget {
  final PasswordModel password;

  const EditPasswordScreen({super.key, required this.password});

  @override
  State<EditPasswordScreen> createState() => _EditPasswordScreenState();
}

class _EditPasswordScreenState extends State<EditPasswordScreen> {
  final FirestoreService firestoreService = FirestoreService();

  late TextEditingController titleController;
  late TextEditingController usernameController;
  late TextEditingController websiteController;
  late TextEditingController passwordController;
  late TextEditingController notesController;

  bool showPassword = false;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.password.title);
    usernameController = TextEditingController(text: widget.password.username);
    websiteController = TextEditingController(text: widget.password.website);
    passwordController = TextEditingController(text: widget.password.password);
    notesController = TextEditingController(text: widget.password.notes);
  }

  @override
  void dispose() {
    titleController.dispose();
    usernameController.dispose();
    websiteController.dispose();
    passwordController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> updatePassword() async {
    final updatedPassword = PasswordModel(
      id: widget.password.id,
      title: titleController.text.trim(),
      username: usernameController.text.trim(),
      password: passwordController.text.trim(),
      website: websiteController.text.trim(),
      notes: notesController.text.trim(),
      createdAt: widget.password.createdAt,
    );

    await firestoreService.updatePassword(updatedPassword);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Password Updated Successfully")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Password")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "App Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: usernameController,
              decoration: const InputDecoration(
                labelText: "Username / Email",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: websiteController,
              decoration: const InputDecoration(
                labelText: "Website",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: passwordController,
              obscureText: !showPassword,
              decoration: InputDecoration(
                labelText: "Password",
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    showPassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      showPassword = !showPassword;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Notes",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: updatePassword,
                child: const Text("Update Password"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
