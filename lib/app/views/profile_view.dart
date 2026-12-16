import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

class ProfileView extends GetView<AuthController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profil toko')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Card(
              child: ListTile(
                  title: const Text('Nama dapur'), subtitle: Text(controller.stallName))),
          Card(child: ListTile(title: const Text('Email'), subtitle: Text(controller.email))),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: controller.logout, child: const Text('Keluar akun')),
        ]),
      );
}
