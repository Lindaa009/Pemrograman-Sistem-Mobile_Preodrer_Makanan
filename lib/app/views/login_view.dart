import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../utils/validators.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _stall = TextEditingController();
  bool _register = false;
  final c = Get.find<AuthController>();

  void _submit() {
    if (!_form.currentState!.validate()) return;
    _register
        ? c.register(_email.text, _pass.text, _stall.text)
        : c.login(_email.text, _pass.text);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.restaurant_rounded,
                      size: 64,
                      color: Color(0xFF0F766E),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Dapur Rumahan',
                      textAlign: TextAlign.center,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Kelola pre-order dari HP-mu',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (_register) ...[
                      TextFormField(
                        controller: _stall,
                        decoration: const InputDecoration(
                          labelText: 'Nama dapur',
                          prefixIcon: Icon(Icons.store_outlined),
                        ),
                        validator: (v) => Validators.required(v, 'Nama dapur'),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pass,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Kata sandi',
                        prefixIcon: Icon(Icons.lock_outline_rounded),
                      ),
                      validator: Validators.password,
                    ),
                    const SizedBox(height: 20),
                    Obx(() => c.errorMessage.value == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              c.errorMessage.value!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          )),
                    Obx(
                      () => FilledButton(
                        onPressed: c.isLoading.value ? null : _submit,
                        child: c.isLoading.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _register ? 'Daftar Toko' : 'Masuk',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => setState(() => _register = !_register),
                      child: Text(
                        _register
                            ? 'Sudah punya akun? Masuk'
                            : 'Daftar toko baru',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
