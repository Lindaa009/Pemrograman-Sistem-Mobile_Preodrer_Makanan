import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/income_controller.dart';
import '../controllers/menu_manage_controller.dart';
import '../controllers/order_controller.dart';
import '../data/models/order_model.dart';
import '../routes/app_routes.dart';
import '../utils/rupiah.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final orders = Get.find<OrderController>();
    final menus = Get.find<MenuManageController>();
    final income = Get.find<IncomeController>();
    return Scaffold(
      appBar: AppBar(title: Text(auth.stallName)),
      body: Obx(() {
        final urgent = orders.orders
            .where((o) => o.status == OrderStatus.menunggu)
            .take(3)
            .toList();
        return ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            _Stat('Pesanan hari ini', '${orders.todayCount}'),
            _Stat('Menunggu', '${orders.countOf(OrderStatus.menunggu)}'),
            _Stat('Sisa kuota', '${menus.totalRemaining}'),
          ]),
          Row(children: [
            _Stat('Penghasilan hari ini', formatRupiah(income.todayIncome)),
            _Stat('Penghasilan bulan ini', formatRupiah(income.monthIncome)),
          ]),
          const SizedBox(height: 20),
          const Text('Segera diproses',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 8),
          if (urgent.isEmpty)
            const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada pesanan baru.'))
          else
            ...urgent.map((o) => Card(
                  child: ListTile(
                    title: Text(o.buyerName),
                    subtitle: Text(o.summary),
                    trailing: Text('Rp${o.total}'),
                    onTap: () => Get.toNamed(Routes.orderDetail, arguments: o.id),
                  ),
                )),
        ]);
      }),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat(this.label, this.value);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFC8361A))),
              ),
              Text(label, style: const TextStyle(fontSize: 12)),
            ]),
          ),
        ),
      );
}
