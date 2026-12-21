import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/menu_manage_controller.dart';
import '../routes/app_routes.dart';
import 'widgets/food_photo.dart';
import 'widgets/state_widgets.dart';

class MenuView extends GetView<MenuManageController> {
  const MenuView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Menu & kuota'),
          actions: [
            IconButton(
              tooltip: 'Bagikan menu hari ini',
              onPressed: controller.shareTodaysMenu,
              icon: const Icon(Icons.share_outlined),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Get.toNamed(Routes.menuForm),
          backgroundColor: const Color(0xFF0F766E),
          foregroundColor: Colors.white,
          elevation: 2,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Tambah menu',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value && controller.menus.isEmpty) {
            return const LoadingBox();
          }

          if (controller.errorMessage.value != null &&
              controller.menus.isEmpty) {
            return ErrorBox(
              message: controller.errorMessage.value!,
              onRetry: controller.retry,
            );
          }

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: SwitchListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text(
                    'Pre-order dibuka',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    controller.poOpen.value
                        ? 'Pelanggan dapat memesan menu'
                        : 'Pemesanan sedang ditutup',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  secondary: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCCFBF1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.storefront_outlined,
                      color: Color(0xFF0F766E),
                    ),
                  ),
                  activeColor: const Color(0xFF0F766E),
                  value: controller.poOpen.value,
                  onChanged: controller.togglePo,
                ),
              ),
              Expanded(
                child: controller.menus.isEmpty
                    ? const EmptyBox(
                        title: 'Belum ada menu',
                        subtitle: 'Ketuk "Tambah menu" untuk mulai.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        itemCount: controller.menus.length,
                        itemBuilder: (_, i) {
                          final m = controller.menus[i];

                          return Card(
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(
                                color: Color(0xFFE2E8F0),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: FoodPhoto(
                                  photoBase64: m.photoBase64,
                                  imageUrl: m.imageUrl,
                                ),
                              ),
                              title: Text(
                                m.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Rp${m.price}',
                                      style: const TextStyle(
                                        color: Color(0xFF0F766E),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Sisa ${m.remaining} dari ${m.quota}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              onTap: () => Get.toNamed(
                                Routes.menuForm,
                                arguments: m,
                              ),
                              trailing: IconButton(
                                tooltip: 'Hapus',
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Color(0xFFDC2626),
                                ),
                                onPressed: () => _confirmDelete(m),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        }),
      );

  void _confirmDelete(m) => Get.defaultDialog(
        title: 'Hapus menu?',
        middleText: m.name,
        textConfirm: 'Hapus',
        textCancel: 'Batal',
        confirmTextColor: Colors.white,
        buttonColor: const Color(0xFFDC2626),
        onConfirm: () {
          controller.remove(m);
          Get.back();
        },
      );
}
