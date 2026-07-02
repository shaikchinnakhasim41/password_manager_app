import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/master_password_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _authService = AuthService();
  final MasterPasswordService _masterPasswordService = MasterPasswordService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController masterPasswordController =
      TextEditingController();
  final TextEditingController confirmMasterPasswordController =
      TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    masterPasswordController.dispose();
    confirmMasterPasswordController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();
    final masterPassword = masterPasswordController.text.trim();
    final confirmMasterPassword = confirmMasterPasswordController.text.trim();

    if (nameController.text.trim().isEmpty) {
      showMessage("Enter your name");
      return;
    }

    if (email.isEmpty) {
      showMessage("Enter email");
      return;
    }

    if (!email.contains("@")) {
      showMessage("Invalid email");
      return;
    }

    if (password.length < 6) {
      showMessage("Password must contain at least 6 characters");
      return;
    }

    if (confirmPassword != password) {
      showMessage("Login passwords do not match.");
      return;
    }

    if (masterPassword.length < 8) {
      showMessage("Master Password must contain at least 8 characters.");
      return;
    }

    if (masterPassword != confirmMasterPassword) {
      showMessage("Master passwords do not match.");
      return;
    }

    if (masterPassword == password) {
      showMessage("Master Password should be different from Login Password.");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await _authService.register(email: email, password: password);
      await _masterPasswordService.createUserSecurity(
        name: nameController.text.trim(),
        email: email,
        masterPassword: masterPassword,
      );
      await _authService.sendVerificationEmail();

      showMessage("Registration Successful. Verification email sent.");

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, "/login");
    } catch (e) {
      showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: SingleChildScrollView(
          child: Column(
            children: [
              CustomTextField(
                controller: nameController,
                hintText: "Full Name",
                icon: Icons.person,
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: emailController,
                hintText: "Email",
                keyboardType: TextInputType.emailAddress,
                icon: Icons.email,
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: passwordController,
                hintText: "Password",
                obscureText: true,
                icon: Icons.lock,
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: confirmPasswordController,
                hintText: "Confirm Password",
                obscureText: true,
                icon: Icons.lock_outline,
              ),

              const SizedBox(height: 30),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Vault Security",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 8),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "This password protects your saved passwords.",
                  style: TextStyle(color: Colors.grey),
                ),
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: masterPasswordController,
                hintText: "Master Password",
                obscureText: true,
                icon: Icons.security,
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: confirmMasterPasswordController,
                hintText: "Confirm Master Password",
                obscureText: true,
                icon: Icons.verified_user,
              ),

              const SizedBox(height: 30),

              isLoading
                  ? const CircularProgressIndicator()
                  : CustomButton(text: "Register", onPressed: register),
            ],
          ),
        ),
      ),
    );
  }
}
