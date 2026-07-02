import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty) {
      showMessage("Please enter your email");
      return;
    }

    if (password.isEmpty) {
      showMessage("Please enter your password");
      return;
    }

    if (!email.contains("@")) {
      showMessage("Please enter a valid email");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final userCredential = await _authService.login(
        email: email,
        password: password,
      );

      if (!userCredential.user!.emailVerified) {
        await _authService.sendVerificationEmail();

        showMessage(
          "Please verify your email first.\nA verification email has been sent.",
        );

        await _authService.logout();

        return;
      }

      if (mounted) {
        Navigator.pushReplacementNamed(context, "/dashboard");
      }
    } on Exception catch (e) {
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Welcome Back")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            CustomTextField(
              controller: emailController,
              hintText: "Email",
              keyboardType: TextInputType.emailAddress,
              icon: Icons.email_outlined,
            ),

            const SizedBox(height: 20),

            CustomTextField(
              controller: passwordController,
              hintText: "Password",
              obscureText: true,
              icon: Icons.lock_outline,
            ),

            const SizedBox(height: 30),

            isLoading
                ? const CircularProgressIndicator()
                : CustomButton(text: "Login", onPressed: login),

            const SizedBox(height: 20),

            TextButton(
              onPressed: () async {
                if (emailController.text.trim().isEmpty) {
                  showMessage("Enter your email first.");
                  return;
                }

                try {
                  await _authService.forgotPassword(
                    emailController.text.trim(),
                  );

                  showMessage("Password reset email sent.");
                } catch (e) {
                  showMessage(e.toString());
                }
              },
              child: const Text("Forgot Password?"),
            ),

            const SizedBox(height: 10),

            TextButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, "/register");
              },
              child: const Text("Create New Account"),
            ),
          ],
        ),
      ),
    );
  }
}
