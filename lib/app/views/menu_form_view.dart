import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/menu_manage_controller.dart';
import '../data/models/menu_item.dart';
import '../utils/validators.dart';
import 'widgets/food_photo.dart';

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

  @override
  void initState() {
    super.initState();
    // Jangan ubah state Rx saat build: ProfileView (Obx) ikut mengamati
    // selectedImageBytes. Tunda sampai frame pertama selesai.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) c.clearSelectedImage();
    });
  }

  void _showImageOptions() {
    Get.bottomSheet(
      SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil foto (Kamera)'),
              onTap: () {
                Get.back();
                c.pickMenuImageFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Get.back();
                c.pickMenuImageFromGallery();
              },
            ),
          ],
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final ok = await c.saveForm(
      editing: editing,
      name: _name.text,
      price: _price.text,
      quota: _quota.text,
    );
    if (ok) Get.back();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(title: Text(editing == null ? 'Tambah menu' : 'Ubah menu')),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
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
                decoration: const InputDecoration(
                  labelText: 'Kuota harian (porsi)',
                ),
                validator: (v) => Validators.positiveInt(v, 'Kuota'),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Obx(() {
                    final bytes = c.selectedImageBytes.value;
                    return SizedBox.square(
                      dimension: 88,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: bytes == null
                            ? FoodPhoto(
                                photoBase64: editing?.photoBase64,
                                imageUrl: editing?.imageUrl,
                                size: 88,
                                borderRadius: 12,
                              )
                            : Image.memory(bytes, fit: BoxFit.cover),
                      ),
                    );
                  }),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => OutlinedButton.icon(
                        onPressed: _showImageOptions,
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(
                          c.selectedImage.value == null
                              ? 'Tambah foto'
                              : 'Ganti foto',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Obx(
                () => FilledButton(
                  onPressed: c.isSaving.value ? null : _save,
                  child:
                      Text(c.isSaving.value ? 'Menyimpan...' : 'Simpan menu'),
                ),
              ),
            ],
          ),
        ),
      );
}
