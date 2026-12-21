import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/order_controller.dart';
import '../data/models/order_model.dart';
import 'widgets/food_photo.dart';

class OrderDetailView extends GetView<OrderController> {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;

    // Amankan argumen yang hilang setelah Hot Restart.
    if (args is! String || args.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail pesanan')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'ID pesanan tidak tersedia.\n'
              'Silakan kembali ke daftar pesanan dan buka detailnya lagi.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final id = args;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail pesanan')),
      body: Obx(() {
        final o = controller.byId(id);

        if (o == null) {
          return const Center(
            child: Text('Pesanan tidak ditemukan'),
          );
        }

        final next = OrderStatus.next(o.status);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              o.buyerName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text('${o.pickupType} · ${o.pickupTime}'),
            if (o.source.isNotEmpty) Text('Sumber: ${o.source}'),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: o.buyerPhone.trim().isEmpty
                  ? null
                  : () => controller.contactBuyer(o),
              icon: const Icon(Icons.chat),
              label: const Text('Kirim kabar via WhatsApp'),
            ),
            if (o.buyerPhone.trim().isEmpty)
              const Text(
                'Tambahkan nomor WhatsApp pada pesanan ini',
              ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    for (final i in o.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            FoodPhoto(
                              photoBase64: i['photoBase64'] is String
                                  ? i['photoBase64'] as String
                                  : null,
                              imageUrl: i['imageUrl'] is String
                                  ? i['imageUrl'] as String
                                  : null,
                              size: 44,
                              borderRadius: 8,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${(i['qty'] as num?)?.toInt() ?? 0}x '
                                '${i['name'] ?? '-'}',
                              ),
                            ),
                            Text(
                              'Rp${((i['qty'] as num?)?.toInt() ?? 0) * ((i['price'] as num?)?.toInt() ?? 0)}',
                            ),
                          ],
                        ),
                      ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Rp${o.total}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (o.note.isNotEmpty)
              Card(
                child: ListTile(
                  title: const Text('Catatan pembeli'),
                  subtitle: Text(o.note),
                ),
              ),
            const SizedBox(height: 8),
            Text('Status: ${o.status}'),
            const SizedBox(height: 16),
            if (next != null) ...[
              FilledButton(
                onPressed: () => controller.advance(o),
                child: Text(
                  OrderStatus.nextLabel(o.status),
                ),
              ),
              if (o.status == OrderStatus.menunggu) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => controller.reject(o),
                  child: const Text('Tolak'),
                ),
              ],
              const SizedBox(height: 8),
              const Text(
                'Status pesanan akan diperbarui setelah disimpan.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ],
          ],
        );
      }),
    );
  }
}
