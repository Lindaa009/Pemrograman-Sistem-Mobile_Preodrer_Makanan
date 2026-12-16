import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'firebase_options.dart'; // dibuat oleh: flutterfire configure

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Sesi Firebase Auth tersimpan di perangkat, jadi pengguna
  // yang sudah login langsung masuk ke beranda.
  final loggedIn = FirebaseAuth.instance.currentUser != null;

  runApp(GetMaterialApp(
    title: 'Dapur Rumahan',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    initialBinding: InitialBinding(),
    initialRoute: loggedIn ? Routes.home : Routes.login,
    getPages: AppPages.pages,
  ));
}
