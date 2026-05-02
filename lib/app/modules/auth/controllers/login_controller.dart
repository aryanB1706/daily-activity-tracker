import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/auth_service.dart';

class LoginController extends GetxController {
  LoginController({AuthService? authService})
      : _authService = authService ?? Get.find<AuthService>();

  final AuthService _authService;
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final isLoginMode = true.obs;
  final isPasswordHidden = true.obs;

  String get title => isLoginMode.value ? 'Welcome back' : 'Create account';
  String get subtitle => isLoginMode.value
      ? 'Log in to keep your daily activity streak moving.'
      : 'Start tracking your steps, food, and hydration today.';
  String get submitLabel => isLoginMode.value ? 'Log in' : 'Create account';
  String get toggleLabel => isLoginMode.value
      ? 'New here? Create an account'
      : 'Already have an account? Log in';

  Future<void> submit() async {
    if (isLoading.value || !(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isLoading.value = true;

    try {
      if (isLoginMode.value) {
        await _authService.login(
          email: emailController.text,
          password: passwordController.text,
        );
      } else {
        await _authService.register(
          email: emailController.text,
          password: passwordController.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      _showError(_messageForAuthError(error));
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  void toggleMode() {
    isLoginMode.toggle();
  }

  void togglePasswordVisibility() {
    isPasswordHidden.toggle();
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Email is required';
    }

    if (!GetUtils.isEmail(email)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  String? validatePassword(String? value) {
    final password = value ?? '';

    if (password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  void _showError(String message) {
    Get.snackbar(
      'Authentication failed',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      backgroundColor: Colors.red.shade50,
      colorText: Colors.red.shade900,
      icon: Icon(Icons.error_outline, color: Colors.red.shade700),
    );
  }

  String _messageForAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'weak-password':
        return 'Please choose a stronger password.';
      case 'network-request-failed':
        return 'Check your internet connection and try again.';
      default:
        return error.message ?? 'Unable to authenticate right now.';
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
