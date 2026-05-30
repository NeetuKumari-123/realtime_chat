import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:realtime_chat_app/app/utils/common/styles/gradients.dart';

import '../../../routes/app_pages.dart';


class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
@override
void initState() {
  super.initState();

  _navigate();
}

Future<void> _navigate() async {
  await Future.delayed(const Duration(seconds: 2));

  if (!mounted) return;

  final user = FirebaseAuth.instance.currentUser;

  Get.offAllNamed(
    user != null ? Routes.HOME : Routes.AUTH,
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppGradients.authBackground
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble,
              size: 100,
              color: Colors.white,
            ),
            SizedBox(height: 20),
            Text(
              'Realtime Chat App',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
       
          ],
        ),
      ),
    );
  }
}