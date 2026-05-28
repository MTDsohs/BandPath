import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/inputs/app_checkbox.dart';
import '../../../core/widgets/inputs/app_text_field.dart';
import '../../../core/widgets/navigation/screen_header.dart';
import '../controllers/auth_controller.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ScreenHeader(
                  title: 'Create Account',
                  subtitle: 'Start your personalized IELTS journey',
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.lg,
                    ),
                    child: Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppSizes.md),
                          AppTextField(
                            controller: controller.emailController,
                            label: 'Email',
                            hint: 'you@example.com',
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: AppSizes.lg),
                          AppTextField(
                            controller: controller.passwordController,
                            label: 'Password',
                            hint: 'At least 6 characters',
                            obscureText: controller.hidePassword.value,
                            suffixIcon: IconButton(
                              onPressed: () => controller.hidePassword.toggle(),
                              icon: Icon(
                                controller.hidePassword.value
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSizes.lg),
                          AppCheckbox(
                            value: controller.agreeToTerms.value,
                            label: 'I agree to the Terms & Privacy Policy',
                            onChanged:
                                (val) => controller.agreeToTerms.value = val,
                          ),
                          const SizedBox(height: AppSizes.xl),
                          AppButton(
                            text: 'Create Account',
                            isLoading: controller.isLoading.value,
                            onPressed: controller.register,
                          ),
                          const SizedBox(height: AppSizes.xl),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                controller.prepareForLogin();
                                Get.offNamed(AppRoutes.login);
                              },
                              child: const Text.rich(
                                TextSpan(
                                  text: 'Already have an account? ',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Log in',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
