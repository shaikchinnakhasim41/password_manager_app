import 'package:flutter/material.dart';
import 'package:password_manager_app/services/password_generator_service.dart';
import 'package:password_manager_app/widgets/custom_button.dart';
import 'package:flutter/services.dart';
import '../models/password_model.dart';
import '../services/firestore_service.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final FirestoreService firestoreService = FirestoreService();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  int length = 16;
  bool includeUppercase = true;
  bool includeLowercase = true;
  bool includeNumbers = true;
  bool includeSymbols = true;
  String generatedPassword = '';

  void generatePassword() {
    setState(() {
      generatedPassword = PasswordGeneratorService.generatePassword(
        length: length,
        includeUppercase: includeUppercase,
        includeLowercase: includeLowercase,
        includeNumbers: includeNumbers,
        includeSymbols: includeSymbols,
      );
    });
  }

  Future<void> savePassword() async {
    if (generatedPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please generate a password first.")),
      );
      return;
    }
    if (titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter an App Name.")),
      );
      return;
    }
    try {
      final password = PasswordModel(
        id: '',
        title: titleController.text.trim(),
        username: usernameController.text.trim(),
        password: generatedPassword,
        website: websiteController.text.trim(),
        notes: notesController.text.trim(),
        createdAt: DateTime.now(),
      );
      await firestoreService.addPassword(password);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password saved successfully!")),
      );
      titleController.clear();
      usernameController.clear();
      websiteController.clear();
      notesController.clear();
      setState(() {
        generatedPassword = '';
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    usernameController.dispose();
    websiteController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Password Generator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, '/vault'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(
                      generatedPassword.isEmpty
                          ? "Tap Generate Password"
                          : generatedPassword,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    if (generatedPassword.isNotEmpty)
                      ElevatedButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: generatedPassword),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Password Copied")),
                          );
                        },
                        icon: const Icon(Icons.copy),
                        label: const Text("Copy Password"),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Text('Length: '),
                  Expanded(
                    child: Slider(
                      value: length.toDouble(),
                      min: 8,
                      max: 32,
                      divisions: 24,
                      label: length.toString(),
                      onChanged: (value) {
                        setState(() => length = value.round());
                      },
                    ),
                  ),
                  Text(length.toString()),
                ],
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Uppercase'),
                value: includeUppercase,
                onChanged: (value) =>
                    setState(() => includeUppercase = value ?? true),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Lowercase'),
                value: includeLowercase,
                onChanged: (value) =>
                    setState(() => includeLowercase = value ?? true),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Numbers'),
                value: includeNumbers,
                onChanged: (value) =>
                    setState(() => includeNumbers = value ?? true),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Symbols'),
                value: includeSymbols,
                onChanged: (value) =>
                    setState(() => includeSymbols = value ?? true),
              ),
              const SizedBox(height: 25),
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
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Notes",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Column(
                children: [
                  CustomButton(
                    text: "Generate Password",
                    onPressed: generatePassword,
                  ),
                  const SizedBox(height: 15),
                  CustomButton(text: "Save Password", onPressed: savePassword),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
