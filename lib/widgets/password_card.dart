import 'package:flutter/material.dart';
import 'package:password_manager_app/models/password_entry.dart';

class PasswordCard extends StatelessWidget {
  final PasswordEntry entry;

  const PasswordCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(entry.title),
        subtitle: Text(entry.username),
        trailing: const Icon(Icons.visibility),
      ),
    );
  }
}
