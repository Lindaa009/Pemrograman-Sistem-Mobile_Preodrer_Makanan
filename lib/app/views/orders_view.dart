import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/order_controller.dart';
import '../data/models/order_model.dart';
import '../routes/app_routes.dart';
import 'widgets/state_widgets.dart';

class OrdersView extends GetView<OrderController> {
  const OrdersView({super.key});

  static const _labels = {
    OrderStatus.menunggu: 'Menunggu',
    OrderStatus.diproses: 'Diproses',
    OrderStatus.siap: 'Siap',
    OrderStatus.selesai: 'Selesai',
    OrderStatus.ditolak: 'Ditolak',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pesanan masuk')),
        body: Column(children: [
          Obx(() => Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(spacing: 8, children: [
                  for (final s in OrderStatus.all)
                    ChoiceChip(
                      label: Text('${_labels[s]} (${controller.countOf(s)})'),
                      selected: controller.filter.value == s,
                      onSelected: (_) => controller.filter.value = s,
                    ),
                ]),
              )),
          Expanded(child: Obx(() {
            if (controller.isLoading.value) return const LoadingBox();
            if (controller.errorMessage.value != null) {
              return ErrorBox(
                  message: controller.errorMessage.value!,
                  onRetry: controller.listen);
            }
            final list = controller.filtered;
            if (list.isEmpty) {
              return const EmptyBox(title: 'Tidak ada pesanan di tahap ini');
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final o = list[i];
                return Card(
                  child: ListTile(
                    title: Text(o.buyerName),
                    subtitle:
                        Text('${o.summary}\n${o.pickupType} · ${o.pickupTime}'),
                    isThreeLine: true,
                    trailing: Text('Rp${o.total}'),
                    onTap: () =>
                        Get.toNamed(Routes.orderDetail, arguments: o.id),
                  ),
                );
              },
            );
          })),
        ]),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Get.toNamed(Routes.orderForm),
          icon: const Icon(Icons.add),
          label: const Text('Catat pesanan'),
        ),
      );
}
