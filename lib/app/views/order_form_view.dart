import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/order_form_controller.dart';
import '../data/models/menu_item.dart';
import 'widgets/state_widgets.dart';

class OrderFormView extends GetView<OrderFormController> {
  const OrderFormView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Catat pesanan')),
        body: Obx(() {
          final availableMenus = controller.availableMenus;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Nama pelanggan',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                onChanged: controller.setBuyerName,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp pembeli (opsional)',
                  helperText: 'Diisi agar konfirmasi bisa dikirim otomatis',
                  hintText: 'Contoh: 08123456789',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                onChanged: controller.setBuyerPhone,
              ),
              const SizedBox(height: 16),
              Text('Menu', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (controller.isLoadingMenus && availableMenus.isEmpty)
                const SizedBox(height: 160, child: LoadingBox())
              else if (controller.menuError != null && availableMenus.isEmpty)
                SizedBox(
                  height: 190,
                  child: ErrorBox(
                    message: controller.menuError!,
                    onRetry: controller.retryMenus,
                  ),
                )
              else if (availableMenus.isEmpty)
                const SizedBox(
                  height: 160,
                  child: EmptyBox(
                    title: 'Tidak ada menu tersedia',
                    subtitle: 'Menu aktif dengan sisa kuota akan ditampilkan.',
                  ),
                )
              else
                ...availableMenus.map(_menuTile),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Rp${controller.total}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Pesanan diambil atau diantar'),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'ambil',
                    label: Text('Ambil'),
                    icon: Icon(Icons.storefront_outlined),
                  ),
                  ButtonSegment(
                    value: 'antar',
                    label: Text('Antar'),
                    icon: Icon(Icons.delivery_dining),
                  ),
                ],
                selected: {controller.pickupType.value},
                onSelectionChanged: (selection) =>
                    controller.setPickupType(selection.first),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Jam pengambilan/pengantaran',
                  hintText: 'Contoh: 10:30',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.datetime,
                onChanged: controller.setPickupTime,
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  border: OutlineInputBorder(),
                ),
                minLines: 2,
                maxLines: 4,
                onChanged: controller.setNote,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: controller.source.value,
                decoration: const InputDecoration(
                  labelText: 'Sumber pesanan',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final source in OrderFormController.sources)
                    DropdownMenuItem(value: source, child: Text(source)),
                ],
                onChanged: (value) {
                  if (value != null) controller.setSource(value);
                },
              ),
              const SizedBox(height: 20),
              Obx(() => FilledButton.icon(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : controller.submit,
                    icon: controller.isSubmitting.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Simpan pesanan'),
                  )),
            ],
          );
        }),
      );

  Widget _menuTile(MenuItem menu) {
    final qty = controller.cart[menu.id] ?? 0;
    return Card(
      child: ListTile(
        title: Text(menu.name),
        subtitle: Text('Rp${menu.price} · sisa ${menu.remaining}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Kurangi ${menu.name}',
              onPressed:
                  qty == 0 ? null : () => controller.changeQuantity(menu, -1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
                width: 24, child: Text('$qty', textAlign: TextAlign.center)),
            IconButton(
              tooltip: 'Tambah ${menu.name}',
              onPressed: qty >= menu.remaining
                  ? null
                  : () => controller.changeQuantity(menu, 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}
