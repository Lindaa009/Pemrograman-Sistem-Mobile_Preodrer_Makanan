import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/order_controller.dart';
import '../data/models/order_model.dart';

class OrderDetailView extends GetView<OrderController> {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final id = Get.arguments as String;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail pesanan')),
      body: Obx(() {
        final o = controller.byId(id);
        if (o == null) return const Center(child: Text('Pesanan tidak ditemukan'));
        final next = OrderStatus.next(o.status);
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text(o.buyerName, style: Theme.of(context).textTheme.titleLarge),
          Text('${o.pickupType} · ${o.pickupTime}'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                for (final i in o.items)
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('${i['qty']}x ${i['name']}'),
                    Text('Rp${(i['qty'] as num) * (i['price'] as num)}'),
                  ]),
                const Divider(),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('Rp${o.total}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
              ]),
            ),
          ),
          if (o.note.isNotEmpty)
            Card(child: ListTile(title: const Text('Catatan pembeli'), subtitle: Text(o.note))),
          const SizedBox(height: 8),
          Text('Status: ${o.status}'),
          const SizedBox(height: 16),
          if (next != null) ...[
            FilledButton(
                onPressed: () => controller.advance(o),
                child: Text(OrderStatus.nextLabel(o.status))),
            if (o.status == OrderStatus.menunggu) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                  onPressed: () => controller.reject(o), child: const Text('Tolak')),
            ],
            const SizedBox(height: 8),
            const Text('Pembeli menerima notifikasi saat status berubah.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          ],
        ]);
      }),
    );
  }
}
