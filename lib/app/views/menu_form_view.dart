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

  static const primary = Color(0xFF0F766E);
  static const heading = Color(0xFF172B4D);
  static const muted = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) c.clearSelectedImage();
    });
  }

  void _showImageOptions() {
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Wrap(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Text(
                  'Pilih foto menu',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: heading,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil foto dari kamera'),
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
      ),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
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
        appBar: AppBar(
          title: Text(editing == null ? 'Tambah menu' : 'Ubah menu'),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Informasi menu',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: heading,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Lengkapi detail menu yang akan dijual.',
                style: TextStyle(
                  fontSize: 14,
                  color: muted,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Nama menu',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Nasi ayam geprek',
                  prefixIcon: Icon(Icons.restaurant_menu_rounded),
                ),
                validator: (v) => Validators.required(v, 'Nama menu'),
              ),
              const SizedBox(height: 20),
              const Text(
                'Harga jual',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Masukkan harga menu',
                  prefixIcon: Icon(Icons.payments_outlined),
                  prefixText: 'Rp ',
                ),
                validator: (v) => Validators.positiveInt(v, 'Harga'),
              ),
              const SizedBox(height: 20),
              const Text(
                'Kuota harian',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _quota,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Jumlah porsi yang tersedia',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                  suffixText: 'porsi',
                ),
                validator: (v) => Validators.positiveInt(v, 'Kuota'),
              ),
              const SizedBox(height: 28),
              const Text(
                'Foto menu',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  children: [
                    Obx(() {
                      final bytes = c.selectedImageBytes.value;

                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: double.infinity,
                          height: 190,
                          child: bytes == null
                              ? FoodPhoto(
                                  photoBase64: editing?.photoBase64,
                                  imageUrl: editing?.imageUrl,
                                  size: 190,
                                  borderRadius: 16,
                                )
                              : Image.memory(
                                  bytes,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: Obx(
                        () => OutlinedButton.icon(
                          onPressed: _showImageOptions,
                          icon: const Icon(
                            Icons.add_photo_alternate_outlined,
                          ),
                          label: Text(
                            c.selectedImage.value == null
                                ? 'Tambah foto'
                                : 'Ganti foto',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: primary,
                            side: const BorderSide(color: primary),
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Obx(
                () => FilledButton.icon(
                  onPressed: c.isSaving.value ? null : _save,
                  icon: c.isSaving.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    c.isSaving.value ? 'Menyimpan...' : 'Simpan menu',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
