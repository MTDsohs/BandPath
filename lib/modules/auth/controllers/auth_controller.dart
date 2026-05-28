import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';

class AuthController extends GetxController {
  AuthController(this._authRepository, this._userRepository);

  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final hidePassword = true.obs;
  final agreeToTerms = false.obs;

  void prepareForLogin({bool keepEmail = true}) {
    if (!keepEmail) {
      emailController.clear();
    }

    passwordController.clear();
    hidePassword.value = true;
    agreeToTerms.value = false;
    isLoading.value = false;
  }

  void prepareForRegister({bool keepEmail = true}) {
    if (!keepEmail) {
      emailController.clear();
    }

    passwordController.clear();
    hidePassword.value = true;
    agreeToTerms.value = false;
    isLoading.value = false;
  }

  void prepareForForgotPassword() {
    passwordController.clear();
    hidePassword.value = true;
    agreeToTerms.value = false;
    isLoading.value = false;
  }

  void clearSensitiveFields() {
    passwordController.clear();
    hidePassword.value = true;
    agreeToTerms.value = false;
  }

  Future<void> login() async {
    try {
      isLoading.value = true;
      final credential = await _authRepository.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final profile = await _userRepository.getUser(credential.user!.uid);

      clearSensitiveFields();

      if (kIsWeb) {
        Get.offAllNamed(AppRoutes.adminDashboard);
        return;
      }

      if (profile?.onboardingCompleted == true) {
        Get.offAllNamed(AppRoutes.home);
      } else {
        Get.offAllNamed(AppRoutes.onboardingGoal);
      }
    } catch (e) {
      Helpers.showError('Login failed. Please check your email and password.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    if (!agreeToTerms.value) {
      Helpers.showError('Please agree to the Terms and Privacy Policy.');
      return;
    }

    try {
      isLoading.value = true;
      final credential = await _authRepository.register(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      await _userRepository.createUser(
        UserModel(
          uid: credential.user!.uid,
          email: credential.user!.email ?? emailController.text.trim(),
          onboardingCompleted: false,
        ),
      );

      clearSensitiveFields();

      Get.offAllNamed(AppRoutes.onboardingGoal);
    } catch (e) {
      Helpers.showError('Registration failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> forgotPassword() async {
    if (emailController.text.isEmpty) {
      Helpers.showError('Please enter your email.');
      return;
    }
    try {
      isLoading.value = true;
      await _authRepository.forgotPassword(emailController.text.trim());
      Helpers.showSuccess('Password reset email sent.');
      Get.back();
    } catch (e) {
      Helpers.showError('Could not send reset email: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _authRepository.logout();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Helpers.showError('Logout failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
