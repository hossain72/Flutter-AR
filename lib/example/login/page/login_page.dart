import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Provider/auth_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/logo_widget.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6A1B9A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Handle back button press
          },
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: const Color(0xFF6A1B9A),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  const LogoWidget(),
                  const SizedBox(height: 10),
                  Text(
                    'শিক্ষক সর্বজনীন আপনাকে স্বাগতম',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'লগইন করুন',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'ইমেইল / মোবাইল নম্বর',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 5),
                  CustomTextField(
                    hintText: 'ইমেইল / মোবাইল নম্বর',
                    value: authProvider.email,
                    onChanged: (value) => authProvider.setEmail(value),
                    isPassword: false,
                  ),
                  if (authProvider.loginState != LoginState.initial) ...[
                    const SizedBox(height: 15),
                    const Text(
                      'পাসওয়ার্ড',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    const SizedBox(height: 5),
                    CustomTextField(
                      hintText: 'পাসওয়ার্ড',
                      value: authProvider.password,
                      onChanged: (value) => authProvider.setPassword(value),
                      isPassword: true,
                      isPasswordVisible: authProvider.isPasswordVisible,
                      togglePasswordVisibility: () =>
                          authProvider.togglePasswordVisibility(),
                    ),
                  ],
                  if (authProvider.loginState == LoginState.initial ||
                      authProvider.loginState == LoginState.emailEntered) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          // Handle forgot password
                        },
                        child: const Text(
                          'পাসওয়ার্ড ভুলে গেছেন?',
                          style: TextStyle(color: Colors.green, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                  if (authProvider.loginState == LoginState.passwordEntered ||
                      authProvider.loginState == LoginState.loginComplete) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () {
                            // Handle forgot password
                          },
                          child: const Text(
                            'পাসওয়ার্ড ভুলে গেছেন?',
                            style: TextStyle(color: Colors.green, fontSize: 12),
                          ),
                        ),
                        if (authProvider.loginState == LoginState.loginComplete)
                          const Text(
                            'ইমেইল কোড পাঠানো হয়েছে',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  CustomButton(
                    text: 'লগইন',
                    onPressed: () => authProvider.login(),
                    isPrimary: true,
                  ),
                  const SizedBox(height: 10),
                  CustomButton(
                    text: 'নিবন্ধন করুন',
                    onPressed: () {
                      // Handle registration
                    },
                    isPrimary: false,
                  ),
                  const SizedBox(height: 15),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        // Handle help
                      },
                      child: const Text(
                        'সাহায্যের জন্য এখানে ক্লিক করুন',
                        style: TextStyle(color: Colors.green, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
