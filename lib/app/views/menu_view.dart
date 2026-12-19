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
          icon: const Icon(Icons.add),
          label: const Text('Tambah menu'),
        ),
        body: Obx(() {
          if (controller.isLoading.value && controller.menus.isEmpty) {
            return const LoadingBox();
          }
          if (controller.errorMessage.value != null &&
              controller.menus.isEmpty) {
            return ErrorBox(
                message: controller.errorMessage.value!,
                onRetry: controller.retry);
          }
          return Column(children: [
            SwitchListTile(
              title: const Text('Pre-order dibuka'),
              value: controller.poOpen.value,
              onChanged: controller.togglePo,
            ),
            Expanded(
              child: controller.menus.isEmpty
                  ? const EmptyBox(
                      title: 'Belum ada menu', subtitle: 'Ketuk "Tambah menu".')
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: controller.menus.length,
                      itemBuilder: (_, i) {
                        final m = controller.menus[i];
                        return Card(
                          child: ListTile(
                            leading: FoodPhoto(
                              photoBase64: m.photoBase64,
                              imageUrl: m.imageUrl,
                            ),
                            title: Text(m.name),
                            subtitle: Text(
                                'Rp${m.price} · sisa ${m.remaining} dari ${m.quota}'),
                            onTap: () =>
                                Get.toNamed(Routes.menuForm, arguments: m),
                            trailing: IconButton(
                              tooltip: 'Hapus',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _confirmDelete(m),
                            ),
                          ),
                        );
                      }),
            ),
          ]);
        }),
      );

  void _confirmDelete(m) => Get.defaultDialog(
        title: 'Hapus menu?',
        middleText: m.name,
        textConfirm: 'Hapus',
        textCancel: 'Batal',
        onConfirm: () {
          controller.remove(m);
          Get.back();
        },
      );
}
