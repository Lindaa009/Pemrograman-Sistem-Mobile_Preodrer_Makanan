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
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: Column(children: [
                  Text('Dapur Rumahan',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  const Text('Kelola pre-order dari HP-mu'),
                  const SizedBox(height: 24),
                  if (_register) ...[
                    TextFormField(
                      controller: _stall,
                      decoration: const InputDecoration(labelText: 'Nama dapur'),
                      validator: (v) => Validators.required(v, 'Nama dapur'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _pass,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Kata sandi'),
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 12),
                  Obx(() => c.errorMessage.value == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(c.errorMessage.value!,
                              style: const TextStyle(color: Colors.red)))),
                  Obx(() => FilledButton(
                        onPressed: c.isLoading.value ? null : _submit,
                        child: c.isLoading.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : Text(_register ? 'Daftar toko' : 'Masuk'),
                      )),
                  TextButton(
                    onPressed: () => setState(() => _register = !_register),
                    child: Text(_register
                        ? 'Sudah punya akun? Masuk'
                        : 'Daftar toko baru'),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}
