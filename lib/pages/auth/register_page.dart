import 'package:flutter/material.dart';
import 'package:toggle_switch/toggle_switch.dart';

import '../../styles/style.dart';
import '../../components/text_field.dart';
import '../../api/services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../../components/toast_notification.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String selectedRole = 'owner';
  int selectedRoleIndex = 0;

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Register
  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // Basic validation
    if (name.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      CustomToast.show(
        context,
        message: 'All fields are required.',
        icon: Icons.warning,
        color: Colors.orange,
      );
      return;
    }

    if (password != confirmPassword) {
      CustomToast.show(
        context,
        message: 'Passwords do not match.',
        icon: Icons.error,
        color: Colors.red,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // Send data to API
      await AuthService.register({
        'name': name,
        'email': email,
        'phone_number': phone,
        'password': password,
        'role': selectedRole,
      });

      if (!mounted) return;

      CustomToast.show(
        context,
        message: 'Registration successful. Please log in.',
        icon: Icons.check_circle,
        color: Colors.green,
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      CustomToast.show(
        context,
        message: e.toString(),
        icon: Icons.error,
        color: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Heading
              Text(
                'Create Account',
                style: AppStyle.heading,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              Text(
                'Sign up to start using Suplain.',
                style: AppStyle.caption,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // Name
              CustomTextField(
                label: 'Full Name',
                hintText: 'Enter your full name',
                controller: nameController,
                prefixIcon: Icons.person_outline,
                borderColor: AppStyle.background,
              ),

              const SizedBox(height: 20),

              // Email
              CustomTextField(
                label: 'Email',
                hintText: 'Enter your email',
                controller: emailController,
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                borderColor: AppStyle.background,
              ),

              const SizedBox(height: 20),

              // Phone
              CustomTextField(
                label: 'Phone Number',
                hintText: 'Enter your phone number',
                controller: phoneController,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                borderColor: AppStyle.background,
              ),

              const SizedBox(height: 20),

              // Role
              Text('Register As', style: AppStyle.body),
              const SizedBox(height: 10),

              ToggleSwitch(
                minWidth: double.infinity,
                minHeight: 48,
                cornerRadius: 12,
                radiusStyle: true,
                initialLabelIndex: selectedRoleIndex,
                totalSwitches: 2,
                labels: const ['Business Owner', 'Supplier'],
                activeBgColors: [
                  [AppStyle.primary],
                  [AppStyle.primary],
                ],
                activeFgColor: Colors.white,
                inactiveBgColor: AppStyle.accent,
                inactiveFgColor: AppStyle.textPrimary,
                onToggle: (index) {
                  if (index != null) {
                    setState(() {
                      selectedRoleIndex = index;
                      selectedRole = index == 0 ? 'owner' : 'supplier';
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              // Password
              CustomTextField(
                label: 'Password',
                hintText: 'Enter your password',
                controller: passwordController,
                prefixIcon: Icons.lock_outline,
                obscureText: !isPasswordVisible,
                borderColor: AppStyle.background,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      isPasswordVisible = !isPasswordVisible;
                    });
                  },
                  icon: Icon(
                    isPasswordVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Confirm Password
              CustomTextField(
                label: 'Confirm Password',
                hintText: 'Re-enter your password',
                borderColor: AppStyle.background,
                controller: confirmPasswordController,
                prefixIcon: Icons.lock_outline,
                obscureText: !isConfirmPasswordVisible,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      isConfirmPasswordVisible = !isConfirmPasswordVisible;
                    });
                  },
                  icon: Icon(
                    isConfirmPasswordVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Register Button
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: isLoading ? null : register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppStyle.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Sign Up'),
                ),
              ),

              const SizedBox(height: 20),

              // Login
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Already have an account?', style: AppStyle.caption),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.login);
                    },
                    child: const Text('Log In'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
