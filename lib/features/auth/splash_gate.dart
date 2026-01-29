import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/app_routes.dart';
import 'auth_controller.dart';

class SplashGate extends StatelessWidget {
  const SplashGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    Future.microtask(() {
      Get.offAllNamed(auth.isLoggedIn.value ? AppRoutes.home : AppRoutes.login);
    });
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}