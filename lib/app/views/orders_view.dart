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

  static const primary = Color(0xFF0F766E);
  static const heading = Color(0xFF172B4D);
  static const muted = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Pesanan masuk'),
        ),
        body: Column(
          children: [
            Obx(
              () => Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final s in OrderStatus.all)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              '${_labels[s]} (${controller.countOf(s)})',
                            ),
                            selected: controller.filter.value == s,
                            onSelected: (_) => controller.filter.value = s,
                            selectedColor: const Color(0xFFCCFBF1),
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: controller.filter.value == s
                                  ? primary
                                  : muted,
                              fontWeight: controller.filter.value == s
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                            side: BorderSide(
                              color: controller.filter.value == s
                                  ? primary
                                  : const Color(0xFFE2E8F0),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const LoadingBox();
                }

                if (controller.errorMessage.value != null) {
                  return ErrorBox(
                    message: controller.errorMessage.value!,
                    onRetry: controller.listen,
                  );
                }

                final list = controller.filtered;

                if (list.isEmpty) {
                  return const EmptyBox(
                    title: 'Tidak ada pesanan di tahap ini',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final o = list[i];
                    final isDelivery = o.pickupType == 'antar';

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
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCCFBF1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            color: primary,
                          ),
                        ),
                        title: Text(
                          o.buyerName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: heading,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDelivery
                                      ? const Color(0xFFDBEAFE)
                                      : const Color(0xFFD1FAE5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isDelivery
                                          ? Icons.delivery_dining_rounded
                                          : Icons.storefront_rounded,
                                      size: 15,
                                      color: isDelivery
                                          ? const Color(0xFF1D4ED8)
                                          : const Color(0xFF047857),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      isDelivery ? 'Diantar' : 'Ambil Sendiri',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isDelivery
                                            ? const Color(0xFF1D4ED8)
                                            : const Color(0xFF047857),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                o.summary,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time_rounded,
                                    size: 14,
                                    color: muted,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '${isDelivery ? 'Jam pengantaran' : 'Jam pengambilan'} · ${o.pickupTime}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        isThreeLine: true,
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: muted,
                        ),
                        onTap: () => Get.toNamed(
                          Routes.orderDetail,
                          arguments: o.id,
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Get.toNamed(Routes.orderForm),
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 2,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Catat pesanan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
}
