import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/menu_manage_controller.dart';
import 'widgets/food_photo.dart';

class ProfileView extends GetView<AuthController> {
  const ProfileView({super.key});

  static const Color teal = Color(0xFF0F766E);
  static const Color navy = Color(0xFF172B4D);
  static const Color slate = Color(0xFF475569);
  static const Color softBg = Color(0xFFF1F5F9);

  @override
  Widget build(BuildContext context) {
    final menus = Get.find<MenuManageController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Profil toko',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: Obx(() {
        final selectedBytes = menus.selectedImageBytes.value;
        final isUploading = menus.isUploadingStallPhoto.value;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Header profil toko
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF99F6E4),
                            width: 2,
                          ),
                        ),
                        child: selectedBytes == null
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
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: teal,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.storefront_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    controller.stallName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Profil pengelola toko',
                    style: TextStyle(
                      color: slate,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: isUploading
                          ? null
                          : () => _showStorePhotoOptions(menus),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: teal,
                        side: const BorderSide(color: teal),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: isUploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: teal,
                              ),
                            )
                          : const Icon(
                              Icons.add_photo_alternate_outlined,
                            ),
                      label: Text(
                        isUploading ? 'Mengunggah foto...' : 'Ubah foto toko',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Informasi toko',
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 14),

            // Nama dapur
            _ProfileInfoCard(
              icon: Icons.store_outlined,
              label: 'Nama dapur',
              value: controller.stallName,
            ),

            const SizedBox(height: 12),

            // Email akun
            _ProfileInfoCard(
              icon: Icons.email_outlined,
              label: 'Email akun',
              value: controller.email,
            ),

            const SizedBox(height: 28),

            // Tombol logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: controller.logout,
                icon: const Icon(Icons.logout),
                label: const Text('Keluar akun'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side: const BorderSide(
                    color: Color(0xFFFECACA),
                  ),
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Center(
              child: Text(
                'Kelola profil dan informasi toko kamu',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12,
                ),
              ),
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
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Ubah foto toko',
                style: TextStyle(
                  color: navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_outlined,
                color: teal,
              ),
              title: const Text('Ambil foto dengan kamera'),
              onTap: () {
                Get.back();
                menus.pickStorePhotoFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: teal,
              ),
              title: const Text('Pilih foto dari galeri'),
              onTap: () {
                Get.back();
                menus.pickStorePhotoFromGallery();
              },
            ),
            const SizedBox(height: 12),
          ],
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
}

class _ProfileInfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFCCFBF1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: ProfileView.teal,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: ProfileView.navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
