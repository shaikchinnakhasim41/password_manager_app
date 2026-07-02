import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'edit_password_screen.dart';
import '../models/password_model.dart';
import '../services/firestore_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final FirestoreService firestoreService = FirestoreService();
  final Set<String> visiblePasswords = {};
  final TextEditingController searchController = TextEditingController();
  String searchText = "";

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Saved Passwords")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search passwords...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<PasswordModel>>(
              stream: firestoreService.getPasswords(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      "Error: ${snapshot.error}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData) {
                  return const Center(child: Text("No data available"));
                }
                final passwords = snapshot.data!.where((password) {
                  return password.title.toLowerCase().contains(searchText) ||
                      password.username.toLowerCase().contains(searchText) ||
                      password.website.toLowerCase().contains(searchText);
                }).toList();
                if (passwords.isEmpty) {
                  return const Center(child: Text("No passwords found"));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: passwords.length,
                  itemBuilder: (context, index) {
                    final password = passwords[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.lock),
                              title: Text(
                                password.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                password.username.isEmpty
                                    ? "No username"
                                    : password.username,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text("Website"),
                              subtitle: Text(
                                password.website.isEmpty
                                    ? "Not provided"
                                    : password.website,
                              ),
                            ),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text("Password"),
                              subtitle: Row(
                                children: [
                                  Expanded(
                                    child: SelectableText(
                                      visiblePasswords.contains(password.id)
                                          ? password.password
                                          : "••••••••••••",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "monospace",
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      visiblePasswords.contains(password.id)
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        if (visiblePasswords.contains(
                                          password.id,
                                        )) {
                                          visiblePasswords.remove(password.id);
                                        } else {
                                          visiblePasswords.add(password.id);
                                        }
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text("Notes"),
                              subtitle: Text(
                                password.notes.isEmpty
                                    ? "No notes"
                                    : password.notes,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Wrap(
                                spacing: 15,
                                runSpacing: 10,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Clipboard.setData(
                                        ClipboardData(text: password.password),
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text("Password Copied"),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.copy),
                                    label: const Text("Copy"),
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color.fromARGB(
                                        255,
                                        200,
                                        125,
                                        11,
                                      ),
                                    ),
                                    onPressed: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => EditPasswordScreen(
                                            password: password,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.edit),
                                    label: const Text("Edit"),
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    onPressed: () async {
                                      final shouldDelete =
                                          await showDialog<bool>(
                                            context: context,
                                            builder: (context) {
                                              return AlertDialog(
                                                title: const Text(
                                                  'Delete Password?',
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.of(
                                                        context,
                                                      ).pop(false);
                                                    },
                                                    child: const Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.of(
                                                        context,
                                                      ).pop(true);
                                                    },
                                                    child: const Text('Delete'),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                      if (shouldDelete != true) return;
                                      await firestoreService.deletePassword(
                                        password.id,
                                      );
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text("Password Deleted"),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.delete),
                                    label: const Text("Delete"),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
