import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/app_routes.dart';
import 'auth_controller.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final u = TextEditingController();
  final p = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(title: Text('login'.tr)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: u, decoration: InputDecoration(labelText: 'username'.tr)),
            const SizedBox(height: 12),
            TextField(
              controller: p,
              decoration: InputDecoration(labelText: 'password'.tr),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final ok = auth.login(u.text, p.text);
                  if (!ok) {
                    Get.snackbar('Error', 'Please enter username & password');
                    return;
                  }
                  Get.offAllNamed(AppRoutes.home);
                },
                child: Text('login'.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }
}