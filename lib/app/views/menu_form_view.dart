import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/menu_manage_controller.dart';
import '../data/models/menu_item.dart';
import '../utils/validators.dart';

class MenuFormView extends StatefulWidget {
  const MenuFormView({super.key});
  @override
  State<MenuFormView> createState() => _MenuFormViewState();
}

class _MenuFormViewState extends State<MenuFormView> {
  final _form = GlobalKey<FormState>();
  final c = Get.find<MenuManageController>();
  late final MenuItem? editing = Get.arguments as MenuItem?;
  late final _name = TextEditingController(text: editing?.name);
  late final _price = TextEditingController(text: editing?.price.toString());
  late final _quota = TextEditingController(text: editing?.quota.toString());

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final item = MenuItem(
      id: editing?.id ?? '',
      name: _name.text.trim(),
      price: int.parse(_price.text.trim()),
      quota: int.parse(_quota.text.trim()),
      sold: editing?.sold ?? 0,
    );
    final ok = await c.save(item, isNew: editing == null);
    if (ok) Get.back();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(editing == null ? 'Tambah menu' : 'Ubah menu')),
        body: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nama menu'),
              validator: (v) => Validators.required(v, 'Nama menu'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga (Rp)'),
              validator: (v) => Validators.positiveInt(v, 'Harga'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _quota,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Kuota harian (porsi)'),
              validator: (v) => Validators.positiveInt(v, 'Kuota'),
            ),
            const SizedBox(height: 24),
            Obx(() => FilledButton(
                  onPressed: c.isSaving.value ? null : _save,
                  child: Text(c.isSaving.value ? 'Menyimpan...' : 'Simpan menu'),
                )),
          ]),
        ),
      );
}
