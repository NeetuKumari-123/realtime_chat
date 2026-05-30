  import 'dart:io';

import 'package:flutter/material.dart';
  import 'package:get/get.dart';
  import 'package:iconsax/iconsax.dart';
  import 'package:realtime_chat_app/app/utils/common/buttons/button.dart';
  import 'package:realtime_chat_app/app/utils/consts/images.dart';


  import '../../../utils/common/containers/circular_container.dart';
  import '../../../utils/common/styles/gradients.dart';
  import '../../../utils/consts/colors.dart';
  import '../controllers/auth_controller.dart';

  class AuthView extends GetView<AuthController> {
    const AuthView({super.key});

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppGradients.authBackground),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal:24,
              ),
              child: Column(
                children: [
                  const Spacer(),

                  /// LOGO
                  CircularContainer(
                    child: Icon(
                      Iconsax.lock_14,
                      size: 50,
                      color: AppColors.white,
                    ),
                  ),

                  const SizedBox(height:32),

                  /// TITLE
                  const Text(
                    'Start Chatting',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),

                  const SizedBox(height: 16), 

                  Text(
                    'Sign in to continue your journey',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.7),
                      fontSize: 16,
                    ),
                  ),

                  const Spacer(),

                  /// GOOGLE BUTTON
                  ///
                  AppButton(
                    title: 'Continue with Google',
                    imagePath: AppImages.googleLogo,
                    backgroundColor: Colors.white,
                    textColor: Colors.black,
                    onTap:controller.loginWithGoogle,
                  ),

                  const SizedBox(height: 18),

                  /// APPLE BUTTON
                if (Platform.isIOS) ...[
  AppButton(
    title: "Continue with Apple",
    imagePath: AppImages.appleLogo,
    backgroundColor: Colors.black,
    textColor: Colors.white,
    onTap: controller.loginWithApple,
  ),
],

                        const SizedBox(height:16),
                  Text(
                    'By continuing, you agree to our Terms & Privacy Policy',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
              const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }
