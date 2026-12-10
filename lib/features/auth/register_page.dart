import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:toggle_switch/toggle_switch.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/widgets/inputs/app_text_field.dart';
import 'package:suplain_application/api/services/auth_service.dart';
import 'package:suplain_application/core/routing/app_routes.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';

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

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      CustomToast.show(
        context,
        message: 'All fields are required.',
        icon: Icons.warning,
        color: AppStyle.accent,
      );
      return;
    }

    if (name.length > 150) {
      CustomToast.show(context, message: 'Name cannot exceed 150 characters.', icon: Icons.warning, color: AppStyle.accent);
      return;
    }
    if (email.length > 255 || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      CustomToast.show(context, message: 'Enter a valid email address.', icon: Icons.warning, color: AppStyle.accent);
      return;
    }
    if (!RegExp(r'^[0-9]{10,15}$').hasMatch(phone)) {
      CustomToast.show(context, message: 'Enter a valid phone number (10–15 digits).', icon: Icons.warning, color: AppStyle.accent);
      return;
    }
    if (password.length < 8) {
      CustomToast.show(context, message: 'Password must contain at least 8 characters.', icon: Icons.warning, color: AppStyle.accent);
      return;
    }

    if (password != confirmPassword) {
      CustomToast.show(
        context,
        message: 'Passwords do not match.',
        icon: Icons.error,
        color: AppStyle.error,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await AuthService.register({
        'name': name,
        'email': email,
        'phone_number': phone,
        'password': password,
        'role': selectedRole,
      });

      // Sign in automatically to store the authentication token.
      await AuthService.login({'email': email, 'password': password});

      if (!mounted) return;

      CustomToast.show(
        context,
        message: 'Registration successful.',
        icon: Icons.check_circle,
        color: AppStyle.success,
      );

      if (selectedRole == 'supplier') {
        context.go(AppRoutes.supplierBusinessProfile);
      } else {
        context.go(AppRoutes.home);
      }
    } catch (e) {
      if (!mounted) return;

      CustomToast.show(
        context,
        message: e.toString(),
        icon: Icons.error,
        color: AppStyle.error,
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

              AppTextField(
                label: 'Full Name',
                hintText: 'Enter your full name',
                controller: nameController,
                prefixIcon: const Icon(Icons.person_outline),
              ),

              const SizedBox(height: 20),

              AppTextField(
                label: "Email",
                hintText: 'Enter your email',
                controller: emailController,
                prefixIcon: const Icon(Icons.email_outlined),
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 20),

              AppTextField(
                label: 'Phone Number',
                hintText: 'Enter your phone number',
                controller: phoneController,
                prefixIcon: const Icon(Icons.phone_outlined),
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 20),

              Text('Register As', style: AppStyle.body),
              const SizedBox(height: 10),

              ToggleSwitch(
                minWidth: double.infinity,
                minHeight: 48,
                cornerRadius: 12,
                radiusStyle: true,
                initialLabelIndex: selectedRoleIndex,
                totalSwitches: 2,
                labels: const ['Business Owner', "Supplier"],
                activeBgColors: [
                  [AppStyle.primary],
                  [AppStyle.primary],
                ],
                activeFgColor: Colors.white,
                inactiveBgColor: AppStyle.border,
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

              AppTextField(
                label: 'Password',
                hintText: 'Enter your password',
                controller: passwordController,
                prefixIcon: const Icon(Icons.lock_outline),
                obscureText: !isPasswordVisible,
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

              AppTextField(
                label: 'Confirm Password',
                hintText: 'Re-enter your password',
                controller: confirmPasswordController,
                prefixIcon: const Icon(Icons.lock_outline),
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

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Already have an account?', style: AppStyle.caption),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.login),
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
