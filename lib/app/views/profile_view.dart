import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/menu_manage_controller.dart';
import 'widgets/food_photo.dart';

class ProfileView extends GetView<AuthController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final menus = Get.find<MenuManageController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil toko')),
      body: Obx(() {
        final selectedBytes = menus.selectedImageBytes.value;
        final isUploading = menus.isUploadingStallPhoto.value;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  selectedBytes == null
                      ? FoodPhoto(
                          photoBase64: menus.stallPhotoBase64.value,
                          imageUrl: null,
                          size: 120,
                          borderRadius: 60,
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(60),
                          child: Image.memory(
                            selectedBytes,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                          ),
                        ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: isUploading
                        ? null
                        : () => _showStorePhotoOptions(menus),
                    icon: isUploading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      isUploading ? 'Mengunggah...' : 'Unggah foto toko',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: const Text('Nama dapur'),
                subtitle: Text(controller.stallName),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Email'),
                subtitle: Text(controller.email),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: controller.logout,
              child: const Text('Keluar akun'),
            ),
          ],
        );
      }),
    );
  }

  void _showStorePhotoOptions(MenuManageController menus) {
    Get.bottomSheet(
      SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil foto (Kamera)'),
              onTap: () {
                Get.back();
                menus.pickStorePhotoFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Get.back();
                menus.pickStorePhotoFromGallery();
              },
            ),
          ],
        ),
      ),
      backgroundColor: Get.theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }
}
